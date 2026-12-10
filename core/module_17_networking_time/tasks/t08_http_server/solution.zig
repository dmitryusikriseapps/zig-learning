const std = @import("std");
const Io = std.Io;
const net = std.Io.net;
const http = std.http;

/// The largest request body `POST /echo` accepts.
pub const max_body_len = 1024;

pub const HandleError = http.Server.Request.ExpectContinueError || error{ReadFailed};

/// Answers one request and returns whether the connection may serve another one.
pub fn handle(request: *http.Server.Request) HandleError!bool {
    _ = request;
    @panic("TODO");
}

pub const ServeError = HandleError || http.Server.ReceiveHeadError;

/// Answers requests on `stream` until the client is done, closes it, and returns the number of answered requests.
pub fn serveConnection(io: Io, stream: net.Stream) ServeError!u32 {
    _ = io;
    _ = stream;
    @panic("TODO");
}
