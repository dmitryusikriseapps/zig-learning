const std = @import("std");
const solution = @import("solution.zig");

test "CountingSink counts written bytes" {
    var counter: solution.CountingSink = .{};
    const sink = counter.sink();
    try std.testing.expectEqual(@as(usize, 3), sink.write("abc"));
    try std.testing.expectEqual(@as(usize, 0), sink.write(""));
    try std.testing.expectEqual(@as(usize, 3), counter.count);
}

test "CountingSink reset clears the count" {
    var counter: solution.CountingSink = .{};
    const sink = counter.sink();
    _ = sink.write("hello");
    sink.reset();
    try std.testing.expectEqual(@as(usize, 0), counter.count);
}

test "writeAll writes every part" {
    var counter: solution.CountingSink = .{};
    const sink = counter.sink();
    try std.testing.expectEqual(@as(usize, 5), sink.writeAll(&.{ "ab", "", "cde" }));
    try std.testing.expectEqual(@as(usize, 0), sink.writeAll(&.{}));
    try std.testing.expectEqual(@as(usize, 5), counter.count);
}

test "BufferSink stores bytes" {
    var storage: [8]u8 = undefined;
    var buffer: solution.BufferSink = .{ .buffer = &storage };
    const sink = buffer.sink();
    try std.testing.expectEqual(@as(usize, 3), sink.write("abc"));
    try std.testing.expectEqual(@as(usize, 2), sink.write("de"));
    try std.testing.expectEqualStrings("abcde", buffer.written());
}

test "BufferSink accepts only what fits" {
    var storage: [5]u8 = undefined;
    var buffer: solution.BufferSink = .{ .buffer = &storage };
    const sink = buffer.sink();
    try std.testing.expectEqual(@as(usize, 3), sink.write("abc"));
    try std.testing.expectEqual(@as(usize, 2), sink.write("defg"));
    try std.testing.expectEqual(@as(usize, 0), sink.write("x"));
    try std.testing.expectEqualStrings("abcde", buffer.written());
}

test "BufferSink reset empties the buffer" {
    var storage: [4]u8 = undefined;
    var buffer: solution.BufferSink = .{ .buffer = &storage };
    const sink = buffer.sink();
    _ = sink.writeAll(&.{ "ab", "cd" });
    sink.reset();
    try std.testing.expectEqualStrings("", buffer.written());
    try std.testing.expectEqual(@as(usize, 2), sink.write("xy"));
    try std.testing.expectEqualStrings("xy", buffer.written());
}

test "TeeSink forwards to both sinks" {
    var counter: solution.CountingSink = .{};
    var storage: [4]u8 = undefined;
    var buffer: solution.BufferSink = .{ .buffer = &storage };
    var tee: solution.TeeSink = .{ .first = counter.sink(), .second = buffer.sink() };
    const sink = tee.sink();
    try std.testing.expectEqual(@as(usize, 4), sink.write("hello"));
    try std.testing.expectEqual(@as(usize, 5), counter.count);
    try std.testing.expectEqualStrings("hell", buffer.written());
}

test "TeeSink reset resets both sinks" {
    var counter: solution.CountingSink = .{};
    var storage: [4]u8 = undefined;
    var buffer: solution.BufferSink = .{ .buffer = &storage };
    var tee: solution.TeeSink = .{ .first = counter.sink(), .second = buffer.sink() };
    const sink = tee.sink();
    _ = sink.write("hi");
    sink.reset();
    try std.testing.expectEqual(@as(usize, 0), counter.count);
    try std.testing.expectEqualStrings("", buffer.written());
}

test "sinks are interchangeable at runtime" {
    var counter: solution.CountingSink = .{};
    var storage: [16]u8 = undefined;
    var buffer: solution.BufferSink = .{ .buffer = &storage };
    const sinks = [_]solution.Sink{ counter.sink(), buffer.sink() };
    for (sinks) |sink| _ = sink.write("zig");
    try std.testing.expectEqual(@as(usize, 3), counter.count);
    try std.testing.expectEqualStrings("zig", buffer.written());
}
