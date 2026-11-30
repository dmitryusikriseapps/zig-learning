const std = @import("std");
const solution = @import("solution.zig");

test "writeGreeting writes a greeting line" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeGreeting(&w, "Zig");
    try std.testing.expectEqualStrings("Hello, Zig!\n", w.buffered());
}

test "writeGreeting accepts an empty name" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeGreeting(&w, "");
    try std.testing.expectEqualStrings("Hello, !\n", w.buffered());
}

test "writeGreeting fills an exactly sized buffer" {
    var buffer: [12]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeGreeting(&w, "Zig");
    try std.testing.expectEqualStrings("Hello, Zig!\n", w.buffered());
}

test "writeGreeting fails when the buffer is too small" {
    var buffer: [11]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeGreeting(&w, "Zig"));
}

test "writeCsvRow separates fields with commas" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeCsvRow(&w, &.{ "id", "name", "score" });
    try std.testing.expectEqualStrings("id,name,score\n", w.buffered());
}

test "writeCsvRow handles one and zero fields" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeCsvRow(&w, &.{"only"});
    try solution.writeCsvRow(&w, &.{});
    try solution.writeCsvRow(&w, &.{ "", "" });
    try std.testing.expectEqualStrings("only\n\n,\n", w.buffered());
}

test "writeCsvRow fails when the buffer is too small" {
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeCsvRow(&w, &.{ "ab", "cd" }));
}

test "writeRule writes dashes" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeRule(&w, 5);
    try solution.writeRule(&w, 0);
    try std.testing.expectEqualStrings("-----\n\n", w.buffered());
}

test "writeRule writes long rules to a growing writer" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    try solution.writeRule(&aw.writer, 1000);
    const written = aw.written();
    try std.testing.expectEqual(@as(usize, 1001), written.len);
    try std.testing.expectEqual(@as(usize, 1000), std.mem.countScalar(u8, written, '-'));
    try std.testing.expectEqual(@as(u8, '\n'), written[1000]);
}

test "writeRule fails when the buffer is too small" {
    var buffer: [5]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeRule(&w, 5));
}

test "writeKeyValue writes decimal values" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeKeyValue(&w, "answer", 42);
    try solution.writeKeyValue(&w, "delta", -7);
    try solution.writeKeyValue(&w, "zero", 0);
    try std.testing.expectEqualStrings("answer=42\ndelta=-7\nzero=0\n", w.buffered());
}

test "writeKeyValue writes the i64 extremes" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    try solution.writeKeyValue(&aw.writer, "min", std.math.minInt(i64));
    try solution.writeKeyValue(&aw.writer, "max", std.math.maxInt(i64));
    try std.testing.expectEqualStrings("min=-9223372036854775808\nmax=9223372036854775807\n", aw.written());
}

test "writeKeyValue fails when the buffer is too small" {
    var buffer: [8]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeKeyValue(&w, "answer", 42));
}

test "writeHexDump writes padded lowercase hex" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeHexDump(&w, &.{ 0xde, 0xad, 0x0b, 0x00, 0xff });
    try std.testing.expectEqualStrings("de ad 0b 00 ff\n", w.buffered());
}

test "writeHexDump handles one and zero bytes" {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeHexDump(&w, &.{0x7});
    try solution.writeHexDump(&w, &.{});
    try std.testing.expectEqualStrings("07\n\n", w.buffered());
}

test "writeHexDump fails when the buffer is too small" {
    var buffer: [5]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeHexDump(&w, &.{ 1, 2 }));
}
