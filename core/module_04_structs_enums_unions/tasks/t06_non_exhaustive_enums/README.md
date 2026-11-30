# T06: Non-Exhaustive Enums

## Description

Represent HTTP status codes as a non-exhaustive enum that also accepts codes without a name.

## Requirements

- `StatusCode` is `enum(u16)` with the named tags `ok = 200`, `created = 201`, `no_content = 204`, `moved_permanently = 301`, `found = 302`, `not_modified = 304`, `bad_request = 400`, `unauthorized = 401`, `forbidden = 403`, `not_found = 404`, `too_many_requests = 429`, `internal_server_error = 500`, `bad_gateway = 502`, `service_unavailable = 503`, `gateway_timeout = 504` and a trailing `_`.
- `StatusCode.Class` is an enum with the tags `informational`, `success`, `redirection`, `client_error`, `server_error`, `invalid`.
- `fromCode(value: u16) StatusCode` returns the status for any `u16`, named or not.
- `code(self: StatusCode) u16` returns the numeric code.
- `isKnown(self: StatusCode) bool` returns whether `self` is one of the named tags.
- `class(self: StatusCode) Class` returns `informational` for `100`–`199`, `success` for `200`–`299`, `redirection` for `300`–`399`, `client_error` for `400`–`499`, `server_error` for `500`–`599` and `invalid` for every other code.
- `isError(self: StatusCode) bool` returns whether the class is `client_error` or `server_error`.
- `isRetryable(self: StatusCode) bool` returns `true` only for `too_many_requests`, `service_unavailable` and `gateway_timeout`.

## Docs

- [Non-exhaustive enum](https://ziglang.org/documentation/0.17.1/#Non-exhaustive-enum)
- [enum](https://ziglang.org/documentation/0.17.1/#enum)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [Namespace](https://ziglang.org/documentation/0.17.1/#Namespace)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)
- [@fromBackingInt](https://ziglang.org/documentation/0.17.1/#fromBackingInt)

## Done When

- `zig build test -Dmodule=04 -Dtask=06` passes.
