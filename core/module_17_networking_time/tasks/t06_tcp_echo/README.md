# T06: TCP Echo

## Description

Listen on a loopback port chosen by the operating system, accept a connection and echo its bytes,
connect a client that sends and reads to the end, and run both concurrently.

## Requirements

- `ServeError` is `std.Io.net.Server.AcceptError || error{ ReadFailed, WriteFailed }`.
- `EchoServer` has the field `server: std.Io.net.Server`.
- `EchoServer.listen(io: std.Io) std.Io.net.IpAddress.ListenError!EchoServer` listens on `127.0.0.1`
  port `0`, so the operating system assigns a free port.
- `EchoServer.port(self: *const EchoServer) u16` returns the assigned port, read from the listening
  socket's address.
- `EchoServer.serveOne(self: *EchoServer, io: std.Io) ServeError!u64` accepts one connection, writes
  every byte it receives back through a buffered stream writer until the client ends its sending
  side, flushes, closes the connection on every path and returns the number of echoed bytes. It
  streams through fixed-size buffers, so messages larger than the buffers work. Canceled while
  waiting for a client, it returns `error.Canceled`.
- `EchoServer.deinit(self: *EchoServer, io: std.Io) void` stops listening.
- `ClientError` is
  `std.Io.net.IpAddress.ConnectError || std.Io.net.ShutdownError || error{ ReadFailed, WriteFailed, StreamTooLong }`.
- `echoClient(io: std.Io, port: u16, message: []const u8, buffer: []u8) ClientError![]u8` connects
  to `127.0.0.1:port`, writes and flushes `message`, ends its sending side with
  `shutdown(io, .send)` so the server sees the end of the stream, then reads the reply until the end
  of the stream into `buffer` and returns the filled part. A reply longer than `buffer` returns
  `error.StreamTooLong`; a reply of exactly `buffer.len` bytes is fine. The connection is closed on
  every path. A port nobody listens on returns `error.ConnectionRefused`.
- `RoundTrip` has fields `reply: []u8` and `served: u64`. `RoundTripError` is
  `std.Io.net.IpAddress.ListenError || std.Io.ConcurrentError || ServeError || ClientError`.
- `roundTrip(io: std.Io, message: []const u8, buffer: []u8) RoundTripError!RoundTrip` creates an
  `EchoServer`, starts its `serveOne` with `io.concurrent`, runs `echoClient` on the calling task,
  awaits the server and returns the reply with the server's byte count. When the client fails, the
  server task is canceled before the error is returned, and the server stops listening on every
  path.
- Sockets bind only to the loopback address; nothing uses a fixed port.

## Docs

- [std.Io.net.IpAddress.listen](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress.listen)
- [std.Io.net.IpAddress.connect](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.IpAddress.connect)
- [std.Io.net.Ip4Address.loopback](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Ip4Address.loopback)
- [std.Io.net.Server](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Server)
- [std.Io.net.Server.accept](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Server.accept)
- [std.Io.net.Socket](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Socket)
- [std.Io.net.Stream](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Stream)
- [std.Io.net.Stream.reader](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Stream.reader)
- [std.Io.net.Stream.writer](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Stream.writer)
- [std.Io.net.Stream.shutdown](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Stream.shutdown)
- [std.Io.Reader.streamRemaining](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.streamRemaining)
- [std.Io.Reader.readSliceShort](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.readSliceShort)
- [std.Io.Reader.peekByte](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.peekByte)
- [std.Io.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.concurrent)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=17 -Dtask=06` passes.
