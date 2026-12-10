const std = @import("std");
const textkit = @import("textkit");

/// Writes the word count and the longest word of `text` as one line.
fn report(writer: *std.Io.Writer, text: []const u8) std.Io.Writer.Error!void {
    try writer.print("{d} words, longest: {s}\n", .{ textkit.countWords(text), textkit.longestWord(text) });
}

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    for (args[1..]) |arg| try report(&stdout.interface, arg);
    try stdout.interface.flush();
}

test report {
    var buffer: [64]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try report(&writer, "build systems compose");
    try std.testing.expectEqualStrings("3 words, longest: systems\n", writer.buffered());
}
