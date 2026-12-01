const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns a caller-owned copy of `words` joined by `separator`, joined by C.
pub fn join(gpa: Allocator, words: []const []const u8, separator: u8) Allocator.Error![]u8 {
    _ = gpa;
    _ = words;
    _ = separator;
    @panic("TODO");
}

/// A zero-terminated string allocated and freed by C.
pub const CText = struct {
    /// Returns `text` repeated `times` times, allocated by C.
    pub fn repeat(text: [:0]const u8, times: usize) error{OutOfMemory}!CText {
        _ = text;
        _ = times;
        @panic("TODO");
    }

    /// Returns the bytes before the terminating `0`.
    pub fn slice(self: CText) []const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Returns a caller-owned copy and frees the C string. On failure, `self` still owns it.
    pub fn toOwned(self: *CText, gpa: Allocator) Allocator.Error![]u8 {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Frees the C string.
    pub fn deinit(self: *CText) void {
        _ = self;
        @panic("TODO");
    }
};

/// Hands a zero-terminated copy of `text` from `std.heap.c_allocator` to C, which frees it,
/// and returns the length C reports.
pub fn giveToC(text: []const u8) error{OutOfMemory}!usize {
    _ = text;
    @panic("TODO");
}
