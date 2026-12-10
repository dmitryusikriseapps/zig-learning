# T07: Framed Protocol

## Description

Split a byte stream into length-prefixed messages over any `std.Io.Reader` and `std.Io.Writer`, with
a maximum frame size, partial reads and clean or broken ends of stream, and run request and response
round trips over TCP.

## Requirements

- A frame is a 4-byte big-endian `u32` payload length followed by the payload. `max_frame_len` is
  `4096`.
- `WriteFrameError` is `error{FrameTooLarge} || std.Io.Writer.Error`.
- `writeFrame(w: *std.Io.Writer, payload: []const u8) WriteFrameError!void` writes one frame without
  flushing. A payload longer than `max_frame_len` returns `error.FrameTooLarge` before anything is
  written.
- `ReadFrameError` is `error{ FrameTooLarge, Truncated, ReadFailed }`.
- `readFrame(r: *std.Io.Reader, buffer: []u8) ReadFrameError!?[]u8` reads one frame, copies its
  payload into `buffer` and returns that part of `buffer`. It returns `null` when the stream ends
  before the first byte of a frame, `error.Truncated` when it ends inside the length prefix or the
  payload, and `error.FrameTooLarge` when the length is above `max_frame_len` or above `buffer.len`,
  without reading the payload. A failing reader returns `error.ReadFailed`.
- `readFrame` works however the bytes arrive, also one byte per read. It only assumes that the
  buffer of `r` holds at least 4 bytes, and never needs it to hold a whole payload.
- `CallError` is `ReadFrameError || WriteFrameError || error{ConnectionClosed}`.
- `call(r: *std.Io.Reader, w: *std.Io.Writer, request: []const u8, buffer: []u8) CallError![]u8`
  writes `request` as a frame, flushes `w` so that the peer can see it, then reads one response
  frame into `buffer` and returns its payload. A clean end of stream instead of a response returns
  `error.ConnectionClosed`.
- `ServeError` is `ReadFrameError || WriteFrameError`.
- `serve(r: *std.Io.Reader, w: *std.Io.Writer, comptime handler: fn ([]const u8, []u8) []const u8) ServeError!u64`
  reads request frames into a `max_frame_len` buffer until a clean end of stream. For each request
  it calls `handler(request, response_buffer)` with a second `max_frame_len` buffer, writes the
  returned slice as a frame and flushes before reading the next request. It returns the number of
  requests answered, or the first error.
- `serveStream(io: std.Io, stream: std.Io.net.Stream, comptime handler: fn ([]const u8, []u8) []const u8) ServeError!u64`
  runs `serve` with a buffered reader and writer of `stream` and closes `stream` before returning,
  on every path.

## Docs

- [std.Io.Writer.writeInt](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.writeInt)
- [std.Io.Writer.flush](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.flush)
- [std.Io.Reader.takeInt](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.takeInt)
- [std.Io.Reader.peekByte](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.peekByte)
- [std.Io.Reader.readSliceAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.readSliceAll)
- [std.Io.Reader.Error](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.Error)
- [std.Io.net.Stream.reader](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Stream.reader)
- [std.Io.net.Stream.writer](https://ziglang.org/documentation/0.17.1/std/#std.Io.net.Stream.writer)
- [std.lang.Endian](https://ziglang.org/documentation/0.17.1/std/#std.lang.Endian)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [while with Optionals](https://ziglang.org/documentation/0.17.1/#while-with-Optionals)

## Done When

- `zig build test -Dmodule=17 -Dtask=07` passes.
