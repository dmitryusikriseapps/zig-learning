const std = @import("std");
const solution = @import("solution.zig");
const Value = solution.Value;

const max_i64: i64 = 9_223_372_036_854_775_807;
const min_i64: i64 = -9_223_372_036_854_775_808;

test "isTruthy for falsy values" {
    try std.testing.expect(!(Value{ .none = {} }).isTruthy());
    try std.testing.expect(!(Value{ .boolean = false }).isTruthy());
    try std.testing.expect(!(Value{ .integer = 0 }).isTruthy());
    try std.testing.expect(!(Value{ .number = 0 }).isTruthy());
    try std.testing.expect(!(Value{ .number = -0.0 }).isTruthy());
    try std.testing.expect(!(Value{ .number = std.math.nan(f64) }).isTruthy());
}

test "isTruthy for truthy values" {
    try std.testing.expect((Value{ .boolean = true }).isTruthy());
    try std.testing.expect((Value{ .integer = -1 }).isTruthy());
    try std.testing.expect((Value{ .number = 0.5 }).isTruthy());
    try std.testing.expect((Value{ .number = std.math.inf(f64) }).isTruthy());
}

test "negate changes the payload in place" {
    var flag = Value{ .boolean = true };
    flag.negate();
    try std.testing.expectEqual(Value{ .boolean = false }, flag);

    var int = Value{ .integer = 5 };
    int.negate();
    try std.testing.expectEqual(Value{ .integer = -5 }, int);

    var num = Value{ .number = 1.5 };
    num.negate();
    try std.testing.expectEqual(Value{ .number = -1.5 }, num);
}

test "negate wraps the smallest integer and keeps none" {
    var int = Value{ .integer = min_i64 };
    int.negate();
    try std.testing.expectEqual(Value{ .integer = min_i64 }, int);

    var none = Value{ .none = {} };
    none.negate();
    try std.testing.expectEqual(Value{ .none = {} }, none);
}

test "increment adds one to numeric values" {
    var int = Value{ .integer = 41 };
    try int.increment();
    try std.testing.expectEqual(Value{ .integer = 42 }, int);

    var num = Value{ .number = 1.5 };
    try num.increment();
    try std.testing.expectEqual(Value{ .number = 2.5 }, num);
}

test "increment reports overflow and keeps the value" {
    var int = Value{ .integer = max_i64 };
    try std.testing.expectError(error.Overflow, int.increment());
    try std.testing.expectEqual(Value{ .integer = max_i64 }, int);
}

test "increment rejects non-numeric values" {
    var none = Value{ .none = {} };
    try std.testing.expectError(error.NotNumeric, none.increment());
    try std.testing.expectEqual(Value{ .none = {} }, none);

    var flag = Value{ .boolean = true };
    try std.testing.expectError(error.NotNumeric, flag.increment());
    try std.testing.expectEqual(Value{ .boolean = true }, flag);
}

test "promote changes the active tag" {
    var flag = Value{ .boolean = true };
    flag.promote();
    try std.testing.expectEqual(Value{ .integer = 1 }, flag);
    flag.promote();
    try std.testing.expectEqual(Value{ .number = 1 }, flag);

    var off = Value{ .boolean = false };
    off.promote();
    try std.testing.expectEqual(Value{ .integer = 0 }, off);
}

test "promote keeps none and numbers" {
    var none = Value{ .none = {} };
    none.promote();
    try std.testing.expectEqual(Value{ .none = {} }, none);

    var num = Value{ .number = -2.25 };
    num.promote();
    try std.testing.expectEqual(Value{ .number = -2.25 }, num);
}

test "eql compares tag and payload" {
    try std.testing.expect((Value{ .none = {} }).eql(.{ .none = {} }));
    try std.testing.expect((Value{ .integer = 3 }).eql(.{ .integer = 3 }));
    try std.testing.expect(!(Value{ .integer = 3 }).eql(.{ .integer = 4 }));
    try std.testing.expect((Value{ .boolean = false }).eql(.{ .boolean = false }));
}

test "eql rejects different tags and NaN" {
    try std.testing.expect(!(Value{ .integer = 1 }).eql(.{ .number = 1 }));
    try std.testing.expect(!(Value{ .boolean = false }).eql(.{ .none = {} }));
    try std.testing.expect(!(Value{ .number = std.math.nan(f64) }).eql(.{ .number = std.math.nan(f64) }));
}

test "sumNumeric adds integers and numbers only" {
    const values = [_]Value{ .{ .integer = 2 }, .{ .number = 0.5 }, .{ .none = {} }, .{ .boolean = true }, .{ .integer = -4 } };
    try std.testing.expectEqual(@as(f64, -1.5), solution.sumNumeric(&values));
}

test "sumNumeric of no numeric values is zero" {
    try std.testing.expectEqual(@as(f64, 0), solution.sumNumeric(&.{}));
    try std.testing.expectEqual(@as(f64, 0), solution.sumNumeric(&.{ .{ .none = {} }, .{ .boolean = true } }));
}
