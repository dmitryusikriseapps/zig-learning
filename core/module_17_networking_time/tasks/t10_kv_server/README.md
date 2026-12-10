# T10: Key-Value Server

## Description

Build a TCP key-value server with a line protocol: a shared store with expiring entries, concurrent
clients with idle timeouts, shutdown by cancelation, and a client that retries connecting with
jittered exponential backoff.

## Requirements

### Store

- `max_key_len` is `64` and `max_value_len` is `256`. `Store` has the fields `gpa`,
  `mutex: std.Io.Mutex = .init`, `map: std.StringHashMapUnmanaged(Entry) = .empty` and the counters
  `hits`, `misses`, `expired` (`u64`, starting at 0). `Entry` is
  `{ value: []u8, expires: ?std.Io.Timestamp }`.
- `Store.init(gpa)` returns an empty store; `deinit()` frees every key, value and the map.
- Every operation except `init` and `deinit` takes `io` and the current time
  `now: std.Io.Timestamp`, and holds `mutex` while it uses the map or the counters, so that many
  tasks can share one store.
- An entry with `expires` set has expired when `now >= expires`. Any operation that finds an expired
  entry removes it, frees its memory, increments `expired` and then treats the key as missing.
- `set(io, key, value, now, ttl: ?std.Io.Duration) SetError!void` returns `error.KeyTooLong` or
  `error.ValueTooLong` for keys or values over the limits, without changing anything. Otherwise it
  stores copies of `key` and `value` (replacing and freeing an older value), expiring at `now + ttl`
  when `ttl` is given and never otherwise. `SetError` is
  `error{ KeyTooLong, ValueTooLong } || Allocator.Error || std.Io.Cancelable`.
- When an allocation fails, `set` returns `error.OutOfMemory`, leaks nothing and leaves the map
  unchanged.
- `get(io, key, now, buffer: *[max_value_len]u8) std.Io.Cancelable!?[]u8` copies the live value into
  `buffer` and returns that part of it, incrementing `hits`, or returns `null`, incrementing
  `misses`.
- `del(io, key, now) std.Io.Cancelable!bool` removes a live entry and returns `true`, or returns
  `false`. It changes neither `hits` nor `misses`.
- `stats(io, now) std.Io.Cancelable!Stats` first removes every expired entry, then returns
  `.{ .keys = <entries>, .hits, .misses, .expired }`.

### Protocol

- `execute(store, io, line, now, out: *std.Io.Writer) ExecuteError!Action` runs one command line and
  writes one response line ending in `\n` to `out`, without flushing. Words are separated by one or
  more spaces. Commands are case-sensitive. It returns `.close` after `QUIT` and `.keep_open`
  otherwise. `ExecuteError` is `Allocator.Error || std.Io.Writer.Error || std.Io.Cancelable`.
- `GET <key>` answers `VALUE <value>` or `NOT_FOUND`.
- `SET <key> <value> [<ttl_ms>]` answers `OK`. `ttl_ms` is a decimal `u32` greater than 0, in
  milliseconds; anything else answers `ERROR invalid ttl`. Keys and values over the limits answer
  `ERROR key too long` or `ERROR value too long`.
- `DEL <key>` answers `DELETED` or `NOT_FOUND`.
- `STATS` answers `STATS keys=<k> hits=<h> misses=<m> expired=<e>`.
- `QUIT` answers `BYE`.
- A line without words answers `ERROR empty command`, an unknown command `ERROR unknown command`,
  and a known command with the wrong number of arguments `ERROR usage`.

### Server

- `readLineTimeout(io, reader, timeout)` behaves as in T09, with the same `ReadLineError`.
- `Server` has the fields `listener: std.Io.net.Server`, `store: *Store`,
  `idle_timeout: std.Io.Duration` and the `std.atomic.Value(u64)` counters `accepted`, `active` and
  `timed_out`, starting at 0.
- `Server.listen(io, listen_port, store, idle_timeout)` listens on `127.0.0.1:listen_port` with
  `reuse_address = true`; port 0 lets the operating system choose. `port()` returns the bound port
  and `deinit(io)` stops listening.
- `run(io)` works like `LineServer.run` in T09: it accepts until accepting fails (including
  cancelation), increments `accepted` and `active`, and serves each connection with
  `serveConnection` on a group that it cancels before returning. A connection whose task cannot be
  started is closed and `active` decremented.
- `serveConnection(io, stream)` reads lines with `readLineTimeout(io, reader, self.idle_timeout)`
  (1024-byte reader and writer buffers). It runs each line with `execute` at
  `std.Io.Clock.awake.now(io)` and flushes the response. It closes the connection after `QUIT`, at
  the end of the stream, or on any error.
- After an idle timeout it first sends `ERROR idle timeout` and increments `timed_out`. After a line
  that does not fit in the reader buffer it first sends `ERROR line too long`.
- Every end of a connection closes the stream and decrements `active`.

### Client

- `RetryPolicy` is `{ attempts: u32, base: std.Io.Duration, cap: std.Io.Duration }`.
  `delay(r, retry)` returns, for retry `retry` (1 for the first retry), `r.uintAtMost(u64, ceiling)`
  nanoseconds. Here `ceiling` is `min(cap, base * 2^(retry - 1))`, computed without overflow: a
  shift that would overflow gives `cap`, and a zero `base` gives `0`.
- `connectWithRetry(io, port, policy, r)` connects to `127.0.0.1:port`, making at most
  `policy.attempts` attempts. Only `error.ConnectionRefused` is retried: after failed attempt `k`
  (if attempts remain) it sleeps `policy.delay(r, k)` on the `.awake` clock. After the last attempt
  it returns the error without sleeping or drawing another delay. Other errors are returned at once.
- `Client.connect(io, port, policy, r)` connects with `connectWithRetry` and sets up the `reader`
  and `writer` fields on the client's own buffers; the client must not move afterwards. `close(io)`
  closes the stream.
- `call(command)` sends `command` and `\n`, flushes, and returns the response line without its `\n`,
  valid until the next call. The end of the stream returns `error.ConnectionClosed`.

## Note

In Zig 0.17.1, `std.Io.Threaded` can lose a cancel request that arrives while the canceled task is
still starting child tasks (`io.concurrent` or `Select.concurrent`, before it awaits them). The
tests cancel a server only once its connection tasks are blocked, so they are not affected. If your
own experiments sometimes hang on shutdown, this std issue may be the cause rather than your code.

## Docs

- [std.Io.Mutex](https://ziglang.org/documentation/0.17.1/std/#std.Io.Mutex)
- [std.StringHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.StringHashMapUnmanaged)
- [std.Io.Timestamp](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timestamp)
- [std.Io.Clock](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock)
- [std.mem.tokenizeScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.tokenizeScalar)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [std.Io.Select](https://ziglang.org/documentation/0.17.1/std/#std.Io.Select)
- [std.Io.Group](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group)
- [std.Io.net.IpAddress.listen](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress.listen)
- [std.Io.net.IpAddress.ListenOptions](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress.ListenOptions)
- [std.Io.net.IpAddress.connect](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress.connect)
- [std.Random.uintAtMost](https://ziglang.org/documentation/0.17.1/std/#std.Random.uintAtMost)
- [@shlWithOverflow](https://ziglang.org/documentation/0.17.1/#shlWithOverflow)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=17 -Dtask=10` passes.
