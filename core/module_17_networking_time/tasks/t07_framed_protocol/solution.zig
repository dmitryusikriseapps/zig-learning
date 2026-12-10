const std = @import("std");
const Io = std.Io;
const net = std.Io.net;

/// The largest payload a frame may carry.
pub const max_frame_len = 4096;

pub const WriteFrameError = error{FrameTooLarge} || Io.Writer.Error;

/// Writes `payload` with a 4-byte big-endian length prefix, without flushing.
pub fn writeFrame(w: *Io.Writer, payload: []const u8) WriteFrameError!void {
    _ = w;
    _ = payload;
    @panic("TODO");
}

pub const ReadFrameError = error{ FrameTooLarge, Truncated, ReadFailed };

/// Reads one frame into `buffer` and returns its payload, or `null` at a clean end of stream.
pub fn readFrame(r: *Io.Reader, buffer: []u8) ReadFrameError!?[]u8 {
    _ = r;
    _ = buffer;
    @panic("TODO");
}

pub const CallError = ReadFrameError || WriteFrameError || error{ConnectionClosed};

/// Sends `request` as a frame, flushes, and returns the response frame read into `buffer`.
pub fn call(r: *Io.Reader, w: *Io.Writer, request: []const u8, buffer: []u8) CallError![]u8 {
    _ = r;
    _ = w;
    _ = request;
    _ = buffer;
    @panic("TODO");
}

pub const ServeError = ReadFrameError || WriteFrameError;

/// Answers every request frame with `handler(request, response_buffer)` until a clean end of stream; returns the request count.
pub fn serve(r: *Io.Reader, w: *Io.Writer, comptime handler: fn ([]const u8, []u8) []const u8) ServeError!u64 {
    _ = r;
    _ = w;
    _ = handler;
    @panic("TODO");
}

/// Runs `serve` on `stream` with buffered stream readers and writers, then closes the stream.
pub fn serveStream(io: Io, stream: net.Stream, comptime handler: fn ([]const u8, []u8) []const u8) ServeError!u64 {
    _ = io;
    _ = stream;
    _ = handler;
    @panic("TODO");
}
