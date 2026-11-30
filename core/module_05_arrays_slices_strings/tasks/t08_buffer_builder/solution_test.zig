const std = @import("std");
const solution = @import("solution.zig");
const Builder = solution.Builder;

test "init starts empty" {
    var buffer: [8]u8 = undefined;
    const builder = Builder.init(&buffer);
    try std.testing.expectEqualStrings("", builder.written());
    try std.testing.expectEqual(@as(usize, 8), builder.remaining());
}

test "append writes text in order" {
    var buffer: [16]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.append("hello");
    try builder.append(", ");
    try builder.append("zig");
    try std.testing.expectEqualStrings("hello, zig", builder.written());
    try std.testing.expectEqual(@as(usize, 6), builder.remaining());
}

test "written points into the buffer" {
    var buffer: [8]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.append("ab");
    try std.testing.expectEqual(@as([*]const u8, &buffer), builder.written().ptr);
}

test "append accepts empty text" {
    var buffer: [0]u8 = .{};
    var builder = Builder.init(&buffer);
    try builder.append("");
    try std.testing.expectEqualStrings("", builder.written());
}

test "append fills the buffer exactly" {
    var buffer: [3]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.append("abc");
    try std.testing.expectEqualStrings("abc", builder.written());
    try std.testing.expectEqual(@as(usize, 0), builder.remaining());
}

test "append returns NoSpaceLeft and writes nothing" {
    var buffer: [4]u8 = @splat('-');
    var builder = Builder.init(&buffer);
    try builder.append("ab");
    try std.testing.expectError(error.NoSpaceLeft, builder.append("cde"));
    try std.testing.expectEqualStrings("ab", builder.written());
    try std.testing.expectEqualStrings("ab--", &buffer);
}

test "appendByte writes single bytes" {
    var buffer: [3]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.appendByte('x');
    try builder.appendByte('y');
    try std.testing.expectEqualStrings("xy", builder.written());
}

test "appendByte returns NoSpaceLeft when full" {
    var buffer: [1]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.appendByte('x');
    try std.testing.expectError(error.NoSpaceLeft, builder.appendByte('y'));
    try std.testing.expectEqualStrings("x", builder.written());
}

test "appendRepeated writes copies" {
    var buffer: [8]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.append("[");
    try builder.appendRepeated('=', 5);
    try builder.appendRepeated('!', 0);
    try builder.append("]");
    try std.testing.expectEqualStrings("[=====]", builder.written());
}

test "appendRepeated returns NoSpaceLeft and writes nothing" {
    var buffer: [4]u8 = @splat('-');
    var builder = Builder.init(&buffer);
    try builder.appendByte('a');
    try std.testing.expectError(error.NoSpaceLeft, builder.appendRepeated('x', 4));
    try std.testing.expectEqualStrings("a---", &buffer);
    try std.testing.expectEqual(@as(usize, 3), builder.remaining());
}

test "reset allows reuse of the buffer" {
    var buffer: [4]u8 = undefined;
    var builder = Builder.init(&buffer);
    try builder.append("full");
    builder.reset();
    try std.testing.expectEqualStrings("", builder.written());
    try std.testing.expectEqual(@as(usize, 4), builder.remaining());
    try builder.append("new");
    try std.testing.expectEqualStrings("new", builder.written());
}
