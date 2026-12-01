/// Zig wrapper of a C byte buffer with a fixed capacity.
pub const Buffer = struct {
    /// Returns a buffer that holds at most `capacity` bytes.
    pub fn init(capacity: usize) error{ InvalidCapacity, OutOfMemory }!Buffer {
        _ = capacity;
        @panic("TODO");
    }

    /// Frees the C buffer.
    pub fn deinit(self: *Buffer) void {
        _ = self;
        @panic("TODO");
    }

    /// Appends `bytes`, or returns `error.Full` and leaves the buffer unchanged.
    pub fn append(self: *Buffer, bytes: []const u8) error{Full}!void {
        _ = self;
        _ = bytes;
        @panic("TODO");
    }

    /// Returns the stored bytes, owned by C and valid until the buffer next changes.
    pub fn slice(self: *const Buffer) []const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the number of bytes that still fit.
    pub fn remaining(self: *const Buffer) usize {
        _ = self;
        @panic("TODO");
    }

    /// Removes every byte.
    pub fn clear(self: *Buffer) void {
        _ = self;
        @panic("TODO");
    }
};
