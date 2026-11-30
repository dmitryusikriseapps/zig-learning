/// Errors raised by network operations.
pub const NetworkError = error{ Timeout, ConnectionRefused, HostUnreachable };

/// Errors raised by file operations.
pub const FileError = error{ FileNotFound, AccessDenied };

/// Errors that cannot be recovered from.
pub const FatalError = FileError || error{OutOfMemory};

/// Every error the application can raise.
pub const AppError = NetworkError || FatalError;

/// Returns the process exit code for `err`.
pub fn exitCode(err: AppError) u8 {
    _ = &err;
    @panic("TODO");
}

/// Returns whether the operation that failed with `err` may be retried.
pub fn isRetryable(err: AppError) bool {
    _ = &err;
    @panic("TODO");
}

/// Returns `0` on success, otherwise the exit code of the error.
pub fn codeOf(result: AppError!void) u8 {
    _ = &result;
    @panic("TODO");
}

/// Returns the payload of `result`, `0` for every `NetworkError`, and propagates every `FatalError`.
pub fn recover(result: AppError!u32) FatalError!u32 {
    _ = &result;
    @panic("TODO");
}

/// Returns the error of `a`, else the error of `b`, else `null`.
pub fn firstError(a: AppError!void, b: AppError!void) ?AppError {
    _ = &a;
    _ = &b;
    @panic("TODO");
}
