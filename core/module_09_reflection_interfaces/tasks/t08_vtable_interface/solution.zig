/// Type-erased destination for bytes.
pub const Sink = struct {
    ptr: *anyopaque,
    vtable: *const VTable,

    /// Functions implementing a `Sink`.
    pub const VTable = struct {
        /// Consumes `bytes` and returns the number of accepted bytes.
        write: *const fn (ptr: *anyopaque, bytes: []const u8) usize,
        /// Discards everything written so far.
        reset: *const fn (ptr: *anyopaque) void,
    };

    /// Calls `vtable.write` with `ptr` and returns the number of accepted bytes.
    pub fn write(self: Sink, bytes: []const u8) usize {
        _ = self;
        _ = bytes;
        @panic("TODO");
    }

    /// Calls `vtable.reset` with `ptr`.
    pub fn reset(self: Sink) void {
        _ = self;
        @panic("TODO");
    }

    /// Writes every part in order and returns the total number of accepted bytes.
    pub fn writeAll(self: Sink, parts: []const []const u8) usize {
        _ = self;
        _ = parts;
        @panic("TODO");
    }
};

/// Sink that counts bytes.
pub const CountingSink = struct {
    count: usize = 0,

    /// Returns a `Sink` that adds `bytes.len` to `count`.
    pub fn sink(self: *CountingSink) Sink {
        _ = self;
        @panic("TODO");
    }
};

/// Sink that stores bytes in a fixed buffer.
pub const BufferSink = struct {
    buffer: []u8,
    len: usize = 0,

    /// Returns a `Sink` that appends as many bytes as fit after `len`.
    pub fn sink(self: *BufferSink) Sink {
        _ = self;
        @panic("TODO");
    }

    /// Returns the first `len` bytes of `buffer`.
    pub fn written(self: *const BufferSink) []const u8 {
        _ = self;
        @panic("TODO");
    }
};

/// Sink that forwards to two sinks.
pub const TeeSink = struct {
    first: Sink,
    second: Sink,

    /// Returns a `Sink` that writes to both sinks and returns the smaller accepted count.
    pub fn sink(self: *TeeSink) Sink {
        _ = self;
        @panic("TODO");
    }
};
