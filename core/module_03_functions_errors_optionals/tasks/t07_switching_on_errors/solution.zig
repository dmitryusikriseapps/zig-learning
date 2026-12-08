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
    return switch (err) {
        AppError.Timeout => 10,
        AppError.ConnectionRefused => 11,
        AppError.HostUnreachable => 12,
        AppError.FileNotFound => 20,
        AppError.AccessDenied => 21,
        AppError.OutOfMemory => 30,
    };
}

/// Returns whether the operation that failed with `err` may be retried.
pub fn isRetryable(err: AppError) bool {
    return err == AppError.Timeout or err == AppError.ConnectionRefused;
}

/// Returns `0` on success, otherwise the exit code of the error.
pub fn codeOf(result: AppError!void) u8 {
    result catch |e| {
        return exitCode(e);
    };

    return 0;
}

/// Returns the payload of `result`, `0` for every `NetworkError`, and propagates every `FatalError`.
pub fn recover(result: AppError!u32) FatalError!u32 {
    return result catch |err| switch (err) {
        AppError.Timeout, AppError.ConnectionRefused, AppError.HostUnreachable => 0,
        AppError.FileNotFound, AppError.AccessDenied, AppError.OutOfMemory => |e| return e,
    };
}

/// Returns the error of `a`, else the error of `b`, else `null`.
pub fn firstError(a: AppError!void, b: AppError!void) ?AppError {
    var err: ?AppError = null;

    a catch |e| {
        err = e;
    };

    b catch |e| {
        if (err == null) {
            err = e;
        }
    };

    return err;
}
