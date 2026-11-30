const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns a caller-owned copy of `text`.
pub fn duplicate(gpa: Allocator, text: []const u8) Allocator.Error![]u8 {
    _ = gpa;
    _ = text;
    @panic("TODO");
}

/// Returns a caller-owned slice of `count` bytes, each equal to `byte`.
pub fn repeatByte(gpa: Allocator, byte: u8, count: usize) Allocator.Error![]u8 {
    _ = gpa;
    _ = byte;
    _ = count;
    @panic("TODO");
}

/// Returns a caller-owned slice `start, start + 1, ..., start + len - 1`.
pub fn sequence(gpa: Allocator, start: i64, len: usize) Allocator.Error![]i64 {
    _ = gpa;
    _ = start;
    _ = len;
    @panic("TODO");
}

/// Returns a caller-owned pointer to a `u32` holding `initial`.
pub fn createCounter(gpa: Allocator, initial: u32) Allocator.Error!*u32 {
    _ = gpa;
    _ = initial;
    @panic("TODO");
}

/// Frees a pointer returned by `createCounter`.
pub fn destroyCounter(gpa: Allocator, counter: *u32) void {
    _ = gpa;
    _ = counter;
    @panic("TODO");
}

/// Takes ownership of `old` and returns a caller-owned slice of `new_len` bytes that keeps the
/// first `@min(old.len, new_len)` bytes of `old` and sets the rest to `fill`.
/// On `error.OutOfMemory`, the caller still owns `old`.
pub fn grow(gpa: Allocator, old: []u8, new_len: usize, fill: u8) Allocator.Error![]u8 {
    _ = gpa;
    _ = old;
    _ = new_len;
    _ = fill;
    @panic("TODO");
}
