const std = @import("std");
const solution = @import("solution.zig");

const Value = solution.Value;

extern fn value_corrupt() solution.CValue;

test "toC builds an int value" {
    const c_value = solution.toC(.{ .int = -42 });
    try std.testing.expectEqual(solution.Kind.int, c_value.kind);
    try std.testing.expectEqual(@as(i64, -42), c_value.payload.int);
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(solution.CValue));
}

test "toC builds a float value" {
    const c_value = solution.toC(.{ .float = 1.5 });
    try std.testing.expectEqual(solution.Kind.float, c_value.kind);
    try std.testing.expectEqual(@as(f64, 1.5), c_value.payload.float);
}

test "toC builds a bytes value" {
    const c_value = solution.toC(.{ .bytes = .{ 1, 2, 3, 4, 5, 6, 7, 8 } });
    try std.testing.expectEqual(solution.Kind.bytes, c_value.kind);
    try std.testing.expectEqualSlices(u8, &.{ 1, 2, 3, 4, 5, 6, 7, 8 }, &c_value.payload.bytes);
}

test "fromC reads the active payload" {
    try std.testing.expectEqual(Value{ .int = 7 }, try solution.fromC(solution.toC(.{ .int = 7 })));
    try std.testing.expectEqual(Value{ .float = -0.25 }, try solution.fromC(solution.toC(.{ .float = -0.25 })));
    const bytes: Value = .{ .bytes = "abcdefgh".* };
    try std.testing.expectEqual(bytes, try solution.fromC(solution.toC(bytes)));
}

test "fromC reads values built in Zig" {
    const c_value: solution.CValue = .{ .kind = .int, .payload = .{ .int = std.math.minInt(i64) } };
    try std.testing.expectEqual(Value{ .int = std.math.minInt(i64) }, try solution.fromC(c_value));
}

test "fromC rejects unknown tags" {
    try std.testing.expectError(error.UnknownKind, solution.fromC(value_corrupt()));
    const zero: solution.CValue = .{ .kind = @fromBackingInt(0), .payload = .{ .int = 0 } };
    try std.testing.expectError(error.UnknownKind, solution.fromC(zero));
}

test "describe returns the C description" {
    var buf: [64]u8 = undefined;
    try std.testing.expectEqualStrings("int:-42", try solution.describe(.{ .int = -42 }, &buf));
    try std.testing.expectEqualStrings("float:3.14", try solution.describe(.{ .float = 3.14159 }, &buf));
    try std.testing.expectEqualStrings("bytes:00ff10200000000a", try solution.describe(.{ .bytes = .{ 0, 0xFF, 0x10, 0x20, 0, 0, 0, 0x0A } }, &buf));
}

test "describe needs room for the terminating zero" {
    var exact: [6]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.describe(.{ .int = 12 }, &exact));
    var fits: [7]u8 = undefined;
    try std.testing.expectEqualStrings("int:12", try solution.describe(.{ .int = 12 }, &fits));
}

test "rawBits reinterprets the payload" {
    try std.testing.expectEqual(@as(u64, @bitCast(@as(i64, -1))), solution.rawBits(.{ .int = -1 }));
    try std.testing.expectEqual(@as(u64, @bitCast(@as(f64, 1.0))), solution.rawBits(.{ .float = 1.0 }));
    try std.testing.expectEqual(std.mem.readInt(u64, "ABCDEFGH", .native), solution.rawBits(.{ .bytes = "ABCDEFGH".* }));
}
