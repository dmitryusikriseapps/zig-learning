# T09: Concurrent Server

## Description

Serve many TCP clients at the same time with an accept loop and an `Io.Group`, disconnect idle
clients with a read timeout, shut every connection down by canceling the loop, and count what
happens with atomic counters.

## Requirements

- `ReadLineError` is
  `error{ Timeout, ReadFailed, StreamTooLong } || std.Io.ConcurrentError || std.Io.Cancelable`.
- `readLineTimeout(io: std.Io, reader: *std.Io.Reader, timeout: std.Io.Duration) ReadLineError!?[]u8`
  returns the next line without its `\n` (the last line may lack it), or `null` at the end of the
  stream, like `takeDelimiter`. If no line arrives within `timeout` on the `.awake` clock it returns
  `error.Timeout`, and a later call can still read the line once it arrives. It races the read
  against a sleep with `std.Io.Select` and needs concurrency: without it, it returns
  `error.ConcurrencyUnavailable`.
- `Stats` holds `std.atomic.Value(u64)` counters, all starting at 0: `accepted`, `active`,
  `completed`, `timed_out`, `rejected` and `lines`.
- `LineServer` has the fields `listener: std.Io.net.Server`, `idle_timeout: std.Io.Duration` and
  `stats: Stats = .{}`.
- `LineServer.listen(io, idle_timeout)` listens on `127.0.0.1` with port 0; `port()` returns the
  assigned port; `deinit(io)` stops listening.
- `LineServer.run(self: *LineServer, io: std.Io) std.Io.net.Server.AcceptError!void` accepts
  connections until accepting fails, which includes `error.Canceled` when the task running it is
  canceled. For every accepted connection it increments `accepted` and `active`, then starts
  `serveConnection` on a group with `std.Io.Group.concurrent`. If the task cannot be started it
  decrements `active`, increments `rejected` and closes the connection.
- Before `run` returns, it cancels the group and so waits for every connection task to finish.
- `LineServer.serveConnection(self: *LineServer, io: std.Io, stream: std.Io.net.Stream) void` reads
  lines with `readLineTimeout(io, reader, self.idle_timeout)`. It answers each line with
  `<n>: <line>\n`, where `n` counts lines on this connection from 1, flushes, and increments
  `lines`.
- A line `quit` answers `bye\n` and ends the connection; it is not counted.
- An idle timeout answers `timeout\n`, increments `timed_out` and ends the connection. Cancelation
  answers `shutdown\n` and ends the connection. The end of the stream or any other error ends the
  connection silently.
- Writing those last messages ignores errors. Every end of a connection closes the stream,
  decrements `active` and increments `completed`.
- Reader and writer buffers of 1024 bytes each are enough.

## Note

In Zig 0.17.1, `std.Io.Threaded` can lose a cancel request that arrives while the canceled task is
still starting child tasks (`io.concurrent` or `Select.concurrent`, before it awaits them). The
tests cancel a server only once its connection tasks are blocked, so they are not affected. If your
own experiments sometimes hang on shutdown, this std issue may be the cause rather than your code.

## Docs

- [std.Io.Group](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group)
- [std.Io.Group.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.concurrent)
- [std.Io.Group.cancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.cancel)
- [std.Io.Select](https://ziglang.org/documentation/0.17.1/std/#std.Io.Select)
- [std.Io.Reader.takeDelimiter](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.takeDelimiter)
- [std.Io.sleep](https://ziglang.org/documentation/0.17.1/std/#std.Io.sleep)
- [std.Io.Cancelable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Cancelable)
- [std.Io.net.Server.accept](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Server.accept)
- [std.Io.net.Server.AcceptError](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Server.AcceptError)
- [std.atomic.Value](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value)
- [defer](https://ziglang.org/documentation/0.17.1/#defer)

## Done When

- `zig build test -Dmodule=17 -Dtask=09` passes.
