const std = @import("std");

/// Inserts `bytes` at `index` into the first `len` bytes of `buffer` and returns the new length.
pub fn insertAt(buffer: []u8, len: usize, index: usize, bytes: []const u8) error{NoSpace}!usize {
    _ = buffer;
    _ = len;
    _ = index;
    _ = bytes;
    @panic("TODO");
}

/// Removes `count` bytes at `start` from the first `len` bytes of `buffer` and returns the new length.
pub fn removeRange(buffer: []u8, len: usize, start: usize, count: usize) usize {
    _ = buffer;
    _ = len;
    _ = start;
    _ = count;
    @panic("TODO");
}

/// Copies the `count` items at `from` to `to`, as if through a temporary copy.
pub fn moveWithin(items: []i32, from: usize, to: usize, count: usize) void {
    _ = items;
    _ = from;
    _ = to;
    _ = count;
    @panic("TODO");
}

/// Moves every item `amount % items.len` positions to the right, wrapping around.
pub fn rotateRight(items: []u8, amount: usize, scratch: []u8) void {
    _ = items;
    _ = amount;
    _ = scratch;
    @panic("TODO");
}

/// A text buffer with a movable gap at the cursor, stored in caller-provided memory.
pub const GapBuffer = struct {
    storage: []u8,
    gap_start: usize,
    gap_end: usize,

    /// Returns an empty buffer whose gap covers all of `storage`.
    pub fn init(storage: []u8) GapBuffer {
        _ = storage;
        @panic("TODO");
    }

    /// Returns the number of text bytes.
    pub fn len(self: *const GapBuffer) usize {
        _ = self;
        @panic("TODO");
    }

    /// Inserts `bytes` at the cursor and moves the cursor past them.
    pub fn insert(self: *GapBuffer, bytes: []const u8) error{NoSpace}!void {
        _ = self;
        _ = bytes;
        @panic("TODO");
    }

    /// Deletes up to `count` bytes before the cursor and returns how many were deleted.
    pub fn deleteBefore(self: *GapBuffer, count: usize) usize {
        _ = self;
        _ = count;
        @panic("TODO");
    }

    /// Moves the cursor to the text index `position`, moving the gap with it.
    pub fn moveCursor(self: *GapBuffer, position: usize) void {
        _ = self;
        _ = position;
        @panic("TODO");
    }

    /// Copies the text into `out` and returns the filled prefix of `out`.
    pub fn copyText(self: *const GapBuffer, out: []u8) []u8 {
        _ = self;
        _ = out;
        @panic("TODO");
    }
};
