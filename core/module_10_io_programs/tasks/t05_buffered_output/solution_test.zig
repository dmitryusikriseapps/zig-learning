const std = @import("std");
const solution = @import("solution.zig");

test "CountingWriter keeps small writes buffered until flush" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [8]u8 = undefined;
    var counting: solution.CountingWriter = .init(&aw.writer, &buffer);
    try counting.interface.writeAll("ab\nc");
    try std.testing.expectEqual(@as(u64, 0), counting.bytes);
    try std.testing.expectEqualStrings("", aw.written());
    try counting.interface.flush();
    try std.testing.expectEqual(@as(u64, 4), counting.bytes);
    try std.testing.expectEqual(@as(u64, 1), counting.newlines);
    try std.testing.expectEqualStrings("ab\nc", aw.written());
}

test "CountingWriter passes on writes larger than the buffer" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [4]u8 = undefined;
    var counting: solution.CountingWriter = .init(&aw.writer, &buffer);
    try counting.interface.writeAll("hello\nworld\n");
    try std.testing.expect(counting.bytes > 0);
    try counting.interface.flush();
    try std.testing.expectEqual(@as(u64, 12), counting.bytes);
    try std.testing.expectEqual(@as(u64, 2), counting.newlines);
    try std.testing.expectEqualStrings("hello\nworld\n", aw.written());
}

test "CountingWriter counts many small writes" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [5]u8 = undefined;
    var counting: solution.CountingWriter = .init(&aw.writer, &buffer);
    for (0..100) |_| try counting.interface.writeAll("ab\n");
    try counting.interface.flush();
    try std.testing.expectEqual(@as(u64, 300), counting.bytes);
    try std.testing.expectEqual(@as(u64, 100), counting.newlines);
    try std.testing.expectEqual(@as(usize, 300), aw.written().len);
}

test "CountingWriter counts repeated bytes" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [4]u8 = undefined;
    var counting: solution.CountingWriter = .init(&aw.writer, &buffer);
    try counting.interface.splatByteAll('\n', 10);
    try counting.interface.splatByteAll('-', 3);
    try counting.interface.flush();
    try std.testing.expectEqual(@as(u64, 13), counting.bytes);
    try std.testing.expectEqual(@as(u64, 10), counting.newlines);
    try std.testing.expectEqualStrings("\n\n\n\n\n\n\n\n\n\n---", aw.written());
}

test "CountingWriter counts formatted output" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [16]u8 = undefined;
    var counting: solution.CountingWriter = .init(&aw.writer, &buffer);
    try counting.interface.print("{d} items\n{s}\n", .{ 42, "done" });
    try counting.interface.flush();
    try std.testing.expectEqualStrings("42 items\ndone\n", aw.written());
    try std.testing.expectEqual(@as(u64, 14), counting.bytes);
    try std.testing.expectEqual(@as(u64, 2), counting.newlines);
}

test "CountingWriter with an empty buffer passes writes on immediately" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var counting: solution.CountingWriter = .init(&aw.writer, &.{});
    try counting.interface.writeAll("a\nb");
    try std.testing.expectEqual(@as(u64, 3), counting.bytes);
    try std.testing.expectEqual(@as(u64, 1), counting.newlines);
    try std.testing.expectEqualStrings("a\nb", aw.written());
}

test "CountingWriter flush without writes passes nothing" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [4]u8 = undefined;
    var counting: solution.CountingWriter = .init(&aw.writer, &buffer);
    try counting.interface.flush();
    try std.testing.expectEqual(@as(u64, 0), counting.bytes);
    try std.testing.expectEqualStrings("", aw.written());
}

test "CountingWriter fails when out fails on write" {
    var out_buffer: [2]u8 = undefined;
    var out: std.Io.Writer = .fixed(&out_buffer);
    var buffer: [4]u8 = undefined;
    var counting: solution.CountingWriter = .init(&out, &buffer);
    try std.testing.expectError(error.WriteFailed, counting.interface.writeAll("abcdefgh"));
}

test "CountingWriter fails when out fails on flush" {
    var out_buffer: [2]u8 = undefined;
    var out: std.Io.Writer = .fixed(&out_buffer);
    var buffer: [8]u8 = undefined;
    var counting: solution.CountingWriter = .init(&out, &buffer);
    try counting.interface.writeAll("abc");
    try std.testing.expectError(error.WriteFailed, counting.interface.flush());
}

test "writeReport writes and flushes every line" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [8]u8 = undefined;
    var indirect: std.testing.WriterIndirect = .init(&aw.writer, &buffer);
    try solution.writeReport(&indirect.interface, "Groceries", &.{ "milk", "eggs" });
    try std.testing.expectEqualStrings("# Groceries\n- milk\n- eggs\n", aw.written());
}

test "writeReport writes only the title without items" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    var buffer: [4]u8 = undefined;
    var indirect: std.testing.WriterIndirect = .init(&aw.writer, &buffer);
    try solution.writeReport(&indirect.interface, "Empty", &.{});
    try std.testing.expectEqualStrings("# Empty\n", aw.written());
}

test "writeReport fails when the writer fails" {
    var w: std.Io.Writer = .failing;
    try std.testing.expectError(error.WriteFailed, solution.writeReport(&w, "Title", &.{"item"}));
}
