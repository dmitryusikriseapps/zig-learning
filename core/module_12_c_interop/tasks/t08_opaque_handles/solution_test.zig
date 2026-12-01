const std = @import("std");
const solution = @import("solution.zig");

extern fn buffer_live_count() c_int;

test "init and deinit manage the C object" {
    const before = buffer_live_count();
    var buffer = try solution.Buffer.init(8);
    try std.testing.expectEqual(before + 1, buffer_live_count());
    buffer.deinit();
    try std.testing.expectEqual(before, buffer_live_count());
}

test "init rejects zero capacity" {
    const before = buffer_live_count();
    try std.testing.expectError(error.InvalidCapacity, solution.Buffer.init(0));
    try std.testing.expectEqual(before, buffer_live_count());
}

test "init maps NULL to OutOfMemory" {
    try std.testing.expectError(error.OutOfMemory, solution.Buffer.init(std.math.maxInt(usize)));
}

test "append stores bytes" {
    var buffer = try solution.Buffer.init(16);
    defer buffer.deinit();
    try std.testing.expectEqualStrings("", buffer.slice());
    try buffer.append("hello");
    try buffer.append(", ");
    try buffer.append("");
    try buffer.append("zig");
    try std.testing.expectEqualStrings("hello, zig", buffer.slice());
    try std.testing.expectEqual(@as(usize, 6), buffer.remaining());
}

test "append rejects bytes that do not fit" {
    var buffer = try solution.Buffer.init(4);
    defer buffer.deinit();
    try buffer.append("abc");
    try std.testing.expectError(error.Full, buffer.append("de"));
    try std.testing.expectEqualStrings("abc", buffer.slice());
    try buffer.append("d");
    try std.testing.expectEqualStrings("abcd", buffer.slice());
    try std.testing.expectEqual(@as(usize, 0), buffer.remaining());
    try std.testing.expectError(error.Full, buffer.append("e"));
}

test "clear empties the buffer" {
    var buffer = try solution.Buffer.init(3);
    defer buffer.deinit();
    try buffer.append("xyz");
    buffer.clear();
    try std.testing.expectEqualStrings("", buffer.slice());
    try std.testing.expectEqual(@as(usize, 3), buffer.remaining());
    try buffer.append("12");
    try std.testing.expectEqualStrings("12", buffer.slice());
}

test "buffers are independent" {
    const before = buffer_live_count();
    var a = try solution.Buffer.init(4);
    var b = try solution.Buffer.init(4);
    try a.append("a");
    try b.append("bb");
    try std.testing.expectEqualStrings("a", a.slice());
    try std.testing.expectEqualStrings("bb", b.slice());
    try std.testing.expectEqual(before + 2, buffer_live_count());
    a.deinit();
    b.deinit();
    try std.testing.expectEqual(before, buffer_live_count());
}
