# T08: HTTP Server

## Description

Serve HTTP/1.1 on an accepted TCP connection with `std.http.Server`: route requests by method and
path, answer with status codes, headers and bodies, keep connections alive, and talk to it with
`std.http.Client`.

## Requirements

- `max_body_len` is `1024`. `HandleError` is
  `std.http.Server.Request.ExpectContinueError || error{ReadFailed}`.
- `handle(request: *std.http.Server.Request) HandleError!bool` answers one request with
  `request.respond` and returns whether the connection may serve another request:
  `request.head.keep_alive`, except after a `413` response, which returns `false`.
- The path is the request target up to the first `?`. Routes:
  - `/health`: `GET` answers `200` with body `ok`.
  - `/hello/<name>` with a non-empty name: `GET` answers `200` with body `Hello, <name>!`.
  - `/echo`: `POST` answers `200` with the request body, read with `request.readerExpectContinue`.
    Its `content-type` is the request's `content-type`, or `application/octet-stream` when there is
    none or it is longer than 64 bytes. Bodies sent with `content-length` and chunked bodies both
    work.
  - A body longer than `max_body_len` answers `413` (`payload_too_large`) with body
    `payload too large` and `keep_alive = false` in the respond options, without reading the rest of
    the body.
  - A known path with another method answers `405` (`method_not_allowed`) with body
    `method not allowed` and an `allow` header with the route's method (`GET` or `POST`).
  - Every other path answers `404` (`not_found`) with body `not found`.
- Every response except the echoed body has the header `content-type: text/plain`, given before any
  other extra header.
- Reading the body invalidates the strings in `request.head`, so everything needed from the head
  (such as the content type) is copied or used before the body is read.
- `ServeError` is `HandleError || std.http.Server.ReceiveHeadError`.
- `serveConnection(io: std.Io, stream: std.Io.net.Stream) ServeError!u32` creates a
  `std.http.Server` on a buffered reader (at least 4096 bytes, the largest accepted head) and writer
  of `stream`, then receives and handles requests until `handle` returns `false` or the client
  closes the connection between requests (`error.HttpConnectionClosing`). It returns the number of
  handled requests and closes `stream` on every path.
- A request whose head cannot be parsed (`error.HttpHeadersInvalid`, such as an unknown method or
  HTTP version) is answered with exactly
  `HTTP/1.1 400 Bad Request\r\nconnection: close\r\ncontent-length: 0\r\n\r\n`, flushed, and ends
  the connection without an error. Other errors from `receiveHead`, such as
  `error.HttpRequestTruncated`, are returned.

## Docs

- [std.http](https://ziglang.org/documentation/0.17.1/std/#std.http)
- [std.http.Server](https://ziglang.org/documentation/0.17.1/std/#std.http.Server)
- [std.http.Server.init](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.init)
- [std.http.Server.receiveHead](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.receiveHead)
- [std.http.Server.Request](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.Request)
- [std.http.Server.Request.Head](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.Request.Head)
- [std.http.Server.Request.respond](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.Request.respond)
- [std.http.Server.Request.RespondOptions](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.Request.RespondOptions)
- [std.http.Server.Request.readerExpectContinue](https://ziglang.org/documentation/0.17.1/std/#std.http.Server.Request.readerExpectContinue)
- [std.http.Method](https://ziglang.org/documentation/0.17.1/std/#std.http.Method)
- [std.http.Status](https://ziglang.org/documentation/0.17.1/std/#std.http.Status)
- [std.http.Header](https://ziglang.org/documentation/0.17.1/std/#std.http.Header)
- [std.http.Client](https://ziglang.org/documentation/0.17.1/std/#std.http.Client)
- [std.http.Client.fetch](https://ziglang.org/documentation/0.17.1/std/#std.http.Client.fetch)
- [std.Io.Reader.readSliceShort](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.readSliceShort)
- [std.mem.startsWith](https://ziglang.org/documentation/0.17.1/std/#std.mem.startsWith)

## Done When

- `zig build test -Dmodule=17 -Dtask=08` passes.
