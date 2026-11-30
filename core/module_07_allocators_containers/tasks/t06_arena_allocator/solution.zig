const std = @import("std");
const Allocator = std.mem.Allocator;

/// Lines of text whose memory all belongs to `arena`.
pub const Document = struct {
    arena: std.heap.ArenaAllocator,
    lines: []const []const u8,

    /// Splits `text` into copied lines allocated from a new arena backed by `gpa`.
    pub fn init(gpa: Allocator, text: []const u8) Allocator.Error!Document {
        _ = gpa;
        _ = text;
        @panic("TODO");
    }

    /// Frees all memory of the document.
    pub fn deinit(self: *Document) void {
        _ = self;
        @panic("TODO");
    }

    /// Returns the first longest line, or `null` when there are no lines.
    pub fn longestLine(self: *const Document) ?[]const u8 {
        _ = self;
        @panic("TODO");
    }

    /// Adds a copy of `line` after the last line.
    pub fn appendLine(self: *Document, line: []const u8) Allocator.Error!void {
        _ = self;
        _ = line;
        @panic("TODO");
    }
};
