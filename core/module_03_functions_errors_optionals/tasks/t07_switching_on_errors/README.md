# T07: Switching on Errors

## Description

Map application errors to exit codes and recover from some errors while propagating the rest.

## Requirements

- `pub const NetworkError = error{ Timeout, ConnectionRefused, HostUnreachable };`
- `pub const FileError = error{ FileNotFound, AccessDenied };`
- `pub const FatalError = FileError || error{OutOfMemory};`
- `pub const AppError = NetworkError || FatalError;`
- `exitCode(err: AppError) u8` returns `10` for `Timeout`, `11` for `ConnectionRefused`, `12` for `HostUnreachable`, `20` for `FileNotFound`, `21` for `AccessDenied` and `30` for `OutOfMemory`, using a `switch` without an `else` prong.
- `isRetryable(err: AppError) bool` returns `true` for `Timeout` and `ConnectionRefused`, otherwise `false`.
- `codeOf(result: AppError!void) u8` returns `0` on success, otherwise `exitCode` of the error.
- `recover(result: AppError!u32) FatalError!u32` returns the payload of `result`, `0` for every `NetworkError`, and propagates every `FatalError`.
- `firstError(a: AppError!void, b: AppError!void) ?AppError` returns the error of `a`, else the error of `b`, else `null`.

## Docs

- [Switching on Errors](https://ziglang.org/documentation/0.17.1/#Switching-on-Errors)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [Merging Error Sets](https://ziglang.org/documentation/0.17.1/#Merging-Error-Sets)
- [catch](https://ziglang.org/documentation/0.17.1/#catch)
- [if](https://ziglang.org/documentation/0.17.1/#if)
- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)

## Done When

- `zig build test -Dmodule=03 -Dtask=07` passes.
