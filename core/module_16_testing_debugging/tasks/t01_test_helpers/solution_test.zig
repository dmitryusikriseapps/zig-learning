const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

const Color = enum { red, green, blue };

const Item = struct {
    name: []const u8,
    count: u32,
    color: Color,
};

const Shape = union(enum) {
    circle: f64,
    rect: struct { w: u32, h: u32 },
    empty,
};

const Inventory = struct {
    owner: ?[]const u8,
    items: []const Item,
    grid: [2][2]u8,
    shape: Shape,
    enabled: bool,
};

fn sampleItems() [2]Item {
    return .{
        .{ .name = "bolt", .count = 10, .color = .red },
        .{ .name = "nut", .count = 4, .color = .blue },
    };
}

test "expectEqualDeep accepts deeply equal values" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    const items = sampleItems();
    var copy = sampleItems();
    const name = try gpa.dupe(u8, "bolt");
    defer gpa.free(name);
    copy[0].name = name;
    const expected: Inventory = .{ .owner = "ann", .items = &items, .grid = .{ .{ 1, 2 }, .{ 3, 4 } }, .shape = .{ .rect = .{ .w = 2, .h = 3 } }, .enabled = true };
    const actual: Inventory = .{ .owner = "ann", .items = &copy, .grid = .{ .{ 1, 2 }, .{ 3, 4 } }, .shape = .{ .rect = .{ .w = 2, .h = 3 } }, .enabled = true };
    try solution.expectEqualDeep(&out.writer, expected, actual);
    try solution.expectEqualDeep(&out.writer, @as(u8, 7), 7);
    try solution.expectEqualDeep(&out.writer, @as(?u8, null), null);
    try solution.expectEqualDeep(&out.writer, Shape.empty, Shape.empty);
    try std.testing.expectEqualStrings("", out.written());
}

fn expectDeepMessage(expected_message: []const u8, expected: anytype, actual: @TypeOf(expected)) !void {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.TestExpectedEqual, solution.expectEqualDeep(&out.writer, expected, actual));
    try std.testing.expectEqualStrings(expected_message, out.written());
}

test "expectEqualDeep reports leaves with their path" {
    try expectDeepMessage("value: expected 3, found 4\n", @as(i32, 3), 4);
    try expectDeepMessage("value: expected true, found false\n", true, false);
    try expectDeepMessage("value: expected 1.5, found 2.5\n", @as(f64, 1.5), 2.5);
    try expectDeepMessage("value: expected .green, found .blue\n", Color.green, Color.blue);
    const items = sampleItems();
    var other = sampleItems();
    other[1].count = 5;
    try expectDeepMessage("value[1].count: expected 4, found 5\n", @as([]const Item, &items), @as([]const Item, &other));
}

test "expectEqualDeep compares slice contents, not addresses" {
    const items = sampleItems();
    var renamed = sampleItems();
    renamed[0].name = "bolT";
    try expectDeepMessage("value[0].name[3]: expected 116, found 84\n", @as([]const Item, &items), @as([]const Item, &renamed));
    try expectDeepMessage("value: expected length 2, found 3\n", @as([]const u8, "ab"), @as([]const u8, "abc"));
}

test "expectEqualDeep checks lengths before elements" {
    try expectDeepMessage("value: expected length 3, found 2\n", @as([]const u8, "abc"), @as([]const u8, "xy"));
}

test "expectEqualDeep reports the first difference in field order" {
    const items = sampleItems();
    const base: Inventory = .{ .owner = "ann", .items = &items, .grid = .{ .{ 1, 2 }, .{ 3, 4 } }, .shape = .{ .circle = 1.0 }, .enabled = true };
    var changed = base;
    changed.grid[1][0] = 9;
    changed.enabled = false;
    try expectDeepMessage("value.grid[1][0]: expected 3, found 9\n", base, changed);
    var flag = base;
    flag.enabled = false;
    try expectDeepMessage("value.enabled: expected true, found false\n", base, flag);
}

test "expectEqualDeep follows optionals and pointers" {
    try expectDeepMessage("value: expected non-null, found null\n", @as(?u8, 1), null);
    try expectDeepMessage("value: expected null, found non-null\n", @as(?u8, null), 1);
    try expectDeepMessage("value.?: expected 1, found 2\n", @as(?u8, 1), 2);
    const items = sampleItems();
    const base: Inventory = .{ .owner = "ann", .items = &items, .grid = @splat(@splat(0)), .shape = .empty, .enabled = true };
    var renamed = base;
    renamed.owner = "bob";
    try expectDeepMessage("value.owner.?[0]: expected 97, found 98\n", base, renamed);
    var none = base;
    none.owner = null;
    try expectDeepMessage("value.owner: expected non-null, found null\n", base, none);
    const a: u16 = 1;
    const b: u16 = 2;
    try expectDeepMessage("value.*: expected 1, found 2\n", &a, &b);
}

test "expectEqualDeep compares union tags and payloads" {
    try expectDeepMessage("value: expected tag circle, found tag empty\n", Shape{ .circle = 2.0 }, Shape.empty);
    try expectDeepMessage("value.circle: expected 2, found 3\n", Shape{ .circle = 2.0 }, Shape{ .circle = 3.0 });
    try expectDeepMessage("value.rect.h: expected 3, found 4\n", Shape{ .rect = .{ .w = 2, .h = 3 } }, Shape{ .rect = .{ .w = 2, .h = 4 } });
}

test "expectEqualDeep reports write failures" {
    var buffer: [4]u8 = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.expectEqualDeep(&out, @as(u8, 1), 2));
}

test "expectApproxEqAbs compares with an absolute tolerance" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.expectApproxEqAbs(&out.writer, 1.0, 1.05, 0.1);
    try solution.expectApproxEqAbs(&out.writer, -2.0, -2.05, 0.1);
    try solution.expectApproxEqAbs(&out.writer, 3.0, 3.0, 0.0);
    try solution.expectApproxEqAbs(&out.writer, std.math.inf(f64), std.math.inf(f64), 0.0);
    try std.testing.expectEqualStrings("", out.written());
    try std.testing.expectError(error.TestExpectedApproxEqAbs, solution.expectApproxEqAbs(&out.writer, 1.0, 1.5, 0.25));
    try std.testing.expectEqualStrings("actual 1.5, not within absolute tolerance 0.25 of expected 1\n", out.written());
}

test "expectApproxEqAbs never accepts NaN" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.TestExpectedApproxEqAbs, solution.expectApproxEqAbs(&out.writer, std.math.nan(f64), std.math.nan(f64), 1.0));
    try std.testing.expectError(error.TestExpectedApproxEqAbs, solution.expectApproxEqAbs(&out.writer, 1.0, std.math.nan(f64), 1e300));
}

test "expectApproxEqRel scales the tolerance with the larger magnitude" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.expectApproxEqRel(&out.writer, 1000.0, 1009.0, 0.01);
    try solution.expectApproxEqRel(&out.writer, 100.0, 110.0, 0.095);
    try solution.expectApproxEqRel(&out.writer, 110.0, 100.0, 0.095);
    try solution.expectApproxEqRel(&out.writer, 1e-9, 1.0001e-9, 1e-3);
    try solution.expectApproxEqRel(&out.writer, 0.0, 0.0, 1e-9);
    try std.testing.expectEqualStrings("", out.written());
    try std.testing.expectError(error.TestExpectedApproxEqRel, solution.expectApproxEqRel(&out.writer, 1.0, 1.05, 0.01));
    try std.testing.expectEqualStrings("actual 1.05, not within relative tolerance 0.01 of expected 1\n", out.written());
    try std.testing.expectError(error.TestExpectedApproxEqRel, solution.expectApproxEqRel(&out.writer, 0.0, 1e-300, 0.5));
}

test "expectEqualSlices reports the first differing index" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.expectEqualSlices(&out.writer, u16, &.{ 1, 2, 3 }, &.{ 1, 2, 3 });
    try solution.expectEqualSlices(&out.writer, u16, &.{}, &.{});
    try std.testing.expectEqualStrings("", out.written());
    try std.testing.expectError(error.TestExpectedEqual, solution.expectEqualSlices(&out.writer, u16, &.{ 1, 2, 3 }, &.{ 1, 5, 3, 4 }));
    try std.testing.expectEqualStrings("slices differ at index 1: expected 2, found 5\n", out.written());
}

test "expectEqualSlices reports length differences after equal prefixes" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.TestExpectedEqual, solution.expectEqualSlices(&out.writer, i8, &.{ -1, 2 }, &.{ -1, 2, 3 }));
    try std.testing.expectEqualStrings("slices differ in length: expected 2, found 3\n", out.written());
    out.clearRetainingCapacity();
    try std.testing.expectError(error.TestExpectedEqual, solution.expectEqualSlices(&out.writer, i8, &.{ -1, 2 }, &.{}));
    try std.testing.expectEqualStrings("slices differ in length: expected 2, found 0\n", out.written());
}

test "expectStringStartsWith checks prefixes" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.expectStringStartsWith(&out.writer, "hello world", "hello");
    try solution.expectStringStartsWith(&out.writer, "hello", "");
    try solution.expectStringStartsWith(&out.writer, "hello", "hello");
    try std.testing.expectEqualStrings("", out.written());
    try std.testing.expectError(error.TestExpectedStartsWith, solution.expectStringStartsWith(&out.writer, "hell", "hello"));
    try std.testing.expectEqualStrings("\"hell\" does not start with \"hello\"\n", out.written());
}

fn parseDigit(c: u8) error{ NotADigit, Empty }!u8 {
    if (c == 0) return error.Empty;
    if (c < '0' or c > '9') return error.NotADigit;
    return c - '0';
}

test "expectError accepts the expected error" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.expectError(&out.writer, error.NotADigit, parseDigit('x'));
    try solution.expectError(&out.writer, error.Empty, parseDigit(0));
    try std.testing.expectEqualStrings("", out.written());
}

test "expectError reports values and other errors" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.TestExpectedError, solution.expectError(&out.writer, error.NotADigit, parseDigit('7')));
    try std.testing.expectEqualStrings("expected error.NotADigit, found a value\n", out.written());
    out.clearRetainingCapacity();
    try std.testing.expectError(error.TestUnexpectedError, solution.expectError(&out.writer, error.NotADigit, parseDigit(0)));
    try std.testing.expectEqualStrings("expected error.NotADigit, found error.Empty\n", out.written());
}
