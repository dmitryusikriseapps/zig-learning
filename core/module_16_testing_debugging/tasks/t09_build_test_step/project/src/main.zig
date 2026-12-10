//! Prints the slug of its arguments, joined with spaces.

const std = @import("std");
const slug = @import("slug");

/// Returns `args` joined with single spaces, allocated with `gpa`.
pub fn joinArgs(gpa: std.mem.Allocator, args: []const []const u8) error{OutOfMemory}![]u8 {
    return std.mem.join(gpa, " ", args);
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const text = try joinArgs(arena, args[1..]);
    const buffer = try arena.alloc(u8, text.len);
    var stdout_buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    try stdout.interface.print("{s}\n", .{try slug.slugify(buffer, text)});
    try stdout.interface.flush();
}

test "joinArgs joins with spaces" {
    const joined = try joinArgs(std.testing.allocator, &.{ "Hello", "big", "World" });
    defer std.testing.allocator.free(joined);
    try std.testing.expectEqualStrings("Hello big World", joined);
}

test "joinArgs and slugify handle the fixtures" {
    const fixtures = @import("fixtures");
    for (fixtures.titles) |title| {
        const joined = try joinArgs(std.testing.allocator, &.{title.text});
        defer std.testing.allocator.free(joined);
        var buffer: [64]u8 = undefined;
        try std.testing.expectEqualStrings(title.slug, try slug.slugify(&buffer, joined));
    }
}
