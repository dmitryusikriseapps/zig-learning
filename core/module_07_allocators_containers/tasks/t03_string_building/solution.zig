const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns a caller-owned string of `parts` with `separator` between neighbours.
pub fn join(gpa: Allocator, parts: []const []const u8, separator: []const u8) Allocator.Error![]u8 {
    _ = gpa;
    _ = parts;
    _ = separator;
    @panic("TODO");
}

/// Returns a caller-owned string of the first byte of every non-empty part.
pub fn initials(gpa: Allocator, parts: []const []const u8) Allocator.Error![]u8 {
    _ = gpa;
    _ = parts;
    @panic("TODO");
}

/// Returns a caller-owned slice of caller-owned copies of `parts`.
pub fn duplicateAll(gpa: Allocator, parts: []const []const u8) Allocator.Error![][]u8 {
    _ = gpa;
    _ = parts;
    @panic("TODO");
}

/// Frees every item of `parts` and then `parts` itself.
pub fn freeAll(gpa: Allocator, parts: [][]u8) void {
    _ = gpa;
    _ = parts;
    @panic("TODO");
}
