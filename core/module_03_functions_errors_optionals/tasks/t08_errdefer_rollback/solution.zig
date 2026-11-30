/// Errors returned when a resource limit is reached.
pub const ResourceError = error{ TooManyFiles, OutOfSpace };

/// Number of currently open files.
pub var open_files: u32 = 0;

/// Number of currently reserved bytes.
pub var reserved_bytes: u64 = 0;

/// Largest allowed value of `open_files`.
pub var max_open_files: u32 = 4;

/// Largest allowed value of `reserved_bytes`.
pub var capacity_bytes: u64 = 1024;

/// Restores `open_files`, `reserved_bytes`, `max_open_files` and `capacity_bytes` to their initial values.
pub fn reset() void {
    @panic("TODO");
}

/// Increments `open_files`, or returns `error.TooManyFiles` when `open_files == max_open_files`.
pub fn openFile() ResourceError!void {
    @panic("TODO");
}

/// Decrements `open_files`. Callers guarantee `open_files > 0`.
pub fn closeFile() void {
    @panic("TODO");
}

/// Adds `bytes` to `reserved_bytes`, or returns `error.OutOfSpace` when the total would exceed `capacity_bytes`.
pub fn reserve(bytes: u64) ResourceError!void {
    _ = bytes;
    @panic("TODO");
}

/// Subtracts `bytes` from `reserved_bytes`. Callers guarantee `bytes <= reserved_bytes`.
pub fn release(bytes: u64) void {
    _ = bytes;
    @panic("TODO");
}

/// Opens one file and reserves `bytes`; on error leaves all counters unchanged.
pub fn openAndReserve(bytes: u64) ResourceError!void {
    _ = bytes;
    @panic("TODO");
}

/// Calls `openAndReserve(bytes_each)` `count` times; on error leaves all counters unchanged.
pub fn openMany(count: u32, bytes_each: u64) ResourceError!void {
    _ = count;
    _ = bytes_each;
    @panic("TODO");
}
