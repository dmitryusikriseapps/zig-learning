const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Tree = solution.Tree;
const Expr = solution.Expr;

fn insertAll(tree: *Tree, allocator: std.mem.Allocator, values: []const i32) !void {
    for (values) |value| try std.testing.expect(try tree.insert(allocator, value));
}

fn expectSorted(tree: *const Tree, expected: []const i32) !void {
    const values = try tree.toSortedSlice(gpa);
    defer gpa.free(values);
    try std.testing.expectEqualSlices(i32, expected, values);
}

test "insert places smaller values left and larger values right" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try insertAll(&tree, gpa, &.{ 5, 3, 8, 1, 4 });
    const root = tree.root.?;
    try std.testing.expectEqual(@as(i32, 5), root.value);
    try std.testing.expectEqual(@as(i32, 3), root.left.?.value);
    try std.testing.expectEqual(@as(i32, 8), root.right.?.value);
    try std.testing.expectEqual(@as(i32, 1), root.left.?.left.?.value);
    try std.testing.expectEqual(@as(i32, 4), root.left.?.right.?.value);
    try std.testing.expectEqual(@as(?*Tree.Node, null), root.right.?.left);
    try std.testing.expectEqual(@as(?*Tree.Node, null), root.right.?.right);
}

test "insert of an existing value returns false without allocating" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try insertAll(&tree, gpa, &.{ 5, 3, 8 });
    try std.testing.expect(!try tree.insert(std.testing.failing_allocator, 3));
    try std.testing.expect(!try tree.insert(std.testing.failing_allocator, 5));
    try expectSorted(&tree, &.{ 3, 5, 8 });
}

test "insert leaves the tree unchanged on failure" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try insertAll(&tree, gpa, &.{ 5, 3 });
    try std.testing.expectError(error.OutOfMemory, tree.insert(std.testing.failing_allocator, 4));
    try std.testing.expect(!tree.contains(4));
    try std.testing.expectEqual(@as(usize, 2), tree.height());
    try expectSorted(&tree, &.{ 3, 5 });
}

test "contains finds inserted values only" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try std.testing.expect(!tree.contains(1));
    try insertAll(&tree, gpa, &.{ 50, 20, 70, 10, 30, 60, 80, -5 });
    for ([_]i32{ 50, 20, 70, 10, 30, 60, 80, -5 }) |value| try std.testing.expect(tree.contains(value));
    for ([_]i32{ 0, 15, 25, 55, 65, 90, -10 }) |value| try std.testing.expect(!tree.contains(value));
}

test "height counts the nodes on the longest path" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), tree.height());
    try insertAll(&tree, gpa, &.{10});
    try std.testing.expectEqual(@as(usize, 1), tree.height());
    try insertAll(&tree, gpa, &.{ 5, 15 });
    try std.testing.expectEqual(@as(usize, 2), tree.height());
    try insertAll(&tree, gpa, &.{ 20, 25, 30 });
    try std.testing.expectEqual(@as(usize, 5), tree.height());
}

test "inserting ascending values builds a chain" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    var value: i32 = 0;
    while (value < 500) : (value += 1) try std.testing.expect(try tree.insert(gpa, value));
    try std.testing.expectEqual(@as(usize, 500), tree.height());
    try std.testing.expect(tree.contains(499));
}

test "toSortedSlice returns the values in ascending order" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try insertAll(&tree, gpa, &.{ 42, -7, 13, 99, 0, 56, -100 });
    try expectSorted(&tree, &.{ -100, -7, 0, 13, 42, 56, 99 });
}

test "toSortedSlice of an empty tree is empty" {
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    try expectSorted(&tree, &.{});
}

test "deinit leaves an empty tree" {
    var tree: Tree = .{};
    try insertAll(&tree, gpa, &.{ 2, 1, 3 });
    tree.deinit(gpa);
    try std.testing.expectEqual(@as(?*Tree.Node, null), tree.root);
    tree.deinit(gpa);
}

fn treeScenario(allocator: std.mem.Allocator) !void {
    var tree: Tree = .{};
    defer tree.deinit(allocator);
    for ([_]i32{ 8, 4, 12, 2, 6, 10, 14, 1, 3, 5, 7 }) |value| _ = try tree.insert(allocator, value);
    const values = try tree.toSortedSlice(allocator);
    defer allocator.free(values);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 10, 12, 14 }, values);
}

test "insert and toSortedSlice leak nothing under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, treeScenario, .{});
}

test "fromSorted puts the middle value at the root" {
    var tree = try Tree.fromSorted(gpa, &.{ 1, 2, 3, 4 });
    defer tree.deinit(gpa);
    const root = tree.root.?;
    try std.testing.expectEqual(@as(i32, 3), root.value);
    try std.testing.expectEqual(@as(i32, 2), root.left.?.value);
    try std.testing.expectEqual(@as(i32, 1), root.left.?.left.?.value);
    try std.testing.expectEqual(@as(?*Tree.Node, null), root.left.?.right);
    try std.testing.expectEqual(@as(i32, 4), root.right.?.value);
    try std.testing.expectEqual(@as(usize, 3), tree.height());
}

test "fromSorted builds a balanced search tree" {
    var values: [100]i32 = undefined;
    for (&values, 0..) |*value, i| value.* = @as(i32, @intCast(i)) * 3 - 50;
    var tree = try Tree.fromSorted(gpa, &values);
    defer tree.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 7), tree.height());
    try expectSorted(&tree, &values);
    try std.testing.expect(tree.contains(-50));
    try std.testing.expect(!tree.contains(-49));
    try std.testing.expect(!try tree.insert(gpa, 247));
    try std.testing.expect(try tree.insert(gpa, 248));
}

test "fromSorted of no values is an empty tree" {
    var tree = try Tree.fromSorted(gpa, &.{});
    defer tree.deinit(gpa);
    try std.testing.expectEqual(@as(?*Tree.Node, null), tree.root);
}

fn fromSortedScenario(allocator: std.mem.Allocator) !void {
    const values = [_]i32{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 };
    var tree = try Tree.fromSorted(allocator, &values);
    defer tree.deinit(allocator);
    try std.testing.expectEqual(@as(usize, 4), tree.height());
}

test "fromSorted leaks nothing under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, fromSortedScenario, .{});
}

const two: Expr = .{ .number = 2 };
const three: Expr = .{ .number = 3 };
const seven: Expr = .{ .number = 7 };
const zero: Expr = .{ .number = 0 };
const minus_one: Expr = .{ .number = -1 };
const max: Expr = .{ .number = std.math.maxInt(i64) };
const min: Expr = .{ .number = std.math.minInt(i64) };

test "eval of a number is the number" {
    try std.testing.expectEqual(@as(i64, 2), try solution.eval(&two));
    try std.testing.expectEqual(@as(i64, std.math.minInt(i64)), try solution.eval(&min));
}

test "eval computes nested expressions" {
    // (2 + 3) * -(7 - 2) = -25
    const sum: Expr = .{ .add = .{ .left = &two, .right = &three } };
    const difference: Expr = .{ .subtract = .{ .left = &seven, .right = &two } };
    const negated: Expr = .{ .negate = &difference };
    const product: Expr = .{ .multiply = .{ .left = &sum, .right = &negated } };
    try std.testing.expectEqual(@as(i64, -25), try solution.eval(&product));
}

test "eval divides truncating toward zero" {
    const quotient: Expr = .{ .divide = .{ .left = &seven, .right = &two } };
    try std.testing.expectEqual(@as(i64, 3), try solution.eval(&quotient));
    const negative_seven: Expr = .{ .negate = &seven };
    const negative_quotient: Expr = .{ .divide = .{ .left = &negative_seven, .right = &two } };
    try std.testing.expectEqual(@as(i64, -3), try solution.eval(&negative_quotient));
}

test "eval reports division by zero" {
    const quotient: Expr = .{ .divide = .{ .left = &seven, .right = &zero } };
    try std.testing.expectError(error.DivisionByZero, solution.eval(&quotient));
    const nested: Expr = .{ .add = .{ .left = &two, .right = &quotient } };
    try std.testing.expectError(error.DivisionByZero, solution.eval(&nested));
}

test "eval reports overflow" {
    const sum: Expr = .{ .add = .{ .left = &max, .right = &two } };
    try std.testing.expectError(error.Overflow, solution.eval(&sum));
    const difference: Expr = .{ .subtract = .{ .left = &min, .right = &two } };
    try std.testing.expectError(error.Overflow, solution.eval(&difference));
    const product: Expr = .{ .multiply = .{ .left = &max, .right = &three } };
    try std.testing.expectError(error.Overflow, solution.eval(&product));
    const negated: Expr = .{ .negate = &min };
    try std.testing.expectError(error.Overflow, solution.eval(&negated));
    const quotient: Expr = .{ .divide = .{ .left = &min, .right = &minus_one } };
    try std.testing.expectError(error.Overflow, solution.eval(&quotient));
}

test "eval evaluates the left operand first and returns the first error" {
    const overflow: Expr = .{ .add = .{ .left = &max, .right = &two } };
    const by_zero: Expr = .{ .divide = .{ .left = &seven, .right = &zero } };
    const overflow_first: Expr = .{ .multiply = .{ .left = &overflow, .right = &by_zero } };
    try std.testing.expectError(error.Overflow, solution.eval(&overflow_first));
    const by_zero_first: Expr = .{ .subtract = .{ .left = &by_zero, .right = &overflow } };
    try std.testing.expectError(error.DivisionByZero, solution.eval(&by_zero_first));
}

test "fallback uses the left value when it succeeds" {
    const quotient: Expr = .{ .divide = .{ .left = &seven, .right = &two } };
    const guarded: Expr = .{ .fallback = .{ .left = &quotient, .right = &zero } };
    try std.testing.expectEqual(@as(i64, 3), try solution.eval(&guarded));
}

test "fallback uses the right value on division by zero" {
    const quotient: Expr = .{ .divide = .{ .left = &seven, .right = &zero } };
    const inner: Expr = .{ .add = .{ .left = &two, .right = &quotient } };
    const guarded: Expr = .{ .fallback = .{ .left = &inner, .right = &three } };
    const sum: Expr = .{ .add = .{ .left = &guarded, .right = &seven } };
    try std.testing.expectEqual(@as(i64, 10), try solution.eval(&sum));
}

test "fallback passes overflow and errors of the right side through" {
    const overflow: Expr = .{ .add = .{ .left = &max, .right = &two } };
    const guarded_overflow: Expr = .{ .fallback = .{ .left = &overflow, .right = &three } };
    try std.testing.expectError(error.Overflow, solution.eval(&guarded_overflow));
    const quotient: Expr = .{ .divide = .{ .left = &seven, .right = &zero } };
    const both: Expr = .{ .fallback = .{ .left = &quotient, .right = &quotient } };
    try std.testing.expectError(error.DivisionByZero, solution.eval(&both));
    const nested: Expr = .{ .fallback = .{ .left = &both, .right = &two } };
    try std.testing.expectEqual(@as(i64, 2), try solution.eval(&nested));
}

fn expectSamePair(original: Expr.Pair, copy: Expr.Pair) anyerror!void {
    try expectSameShape(original.left, copy.left);
    try expectSameShape(original.right, copy.right);
}

fn expectSameShape(original: *const Expr, copy: *const Expr) anyerror!void {
    try std.testing.expect(original != copy);
    switch (original.*) {
        .number => |n| {
            try std.testing.expect(copy.* == .number);
            try std.testing.expectEqual(n, copy.number);
        },
        .negate => |operand| {
            try std.testing.expect(copy.* == .negate);
            try expectSameShape(operand, copy.negate);
        },
        .add => |pair| {
            try std.testing.expect(copy.* == .add);
            try expectSamePair(pair, copy.add);
        },
        .subtract => |pair| {
            try std.testing.expect(copy.* == .subtract);
            try expectSamePair(pair, copy.subtract);
        },
        .multiply => |pair| {
            try std.testing.expect(copy.* == .multiply);
            try expectSamePair(pair, copy.multiply);
        },
        .divide => |pair| {
            try std.testing.expect(copy.* == .divide);
            try expectSamePair(pair, copy.divide);
        },
        .fallback => |pair| {
            try std.testing.expect(copy.* == .fallback);
            try expectSamePair(pair, copy.fallback);
        },
    }
}

const sample_sum: Expr = .{ .add = .{ .left = &two, .right = &three } };
const sample_quotient: Expr = .{ .divide = .{ .left = &seven, .right = &zero } };
const sample_guarded: Expr = .{ .fallback = .{ .left = &sample_quotient, .right = &sample_sum } };
const sample_negated: Expr = .{ .negate = &sample_guarded };
const sample_difference: Expr = .{ .subtract = .{ .left = &sample_negated, .right = &seven } };
const sample: Expr = .{ .multiply = .{ .left = &sample_difference, .right = &sample_sum } };

test "clone makes a deep copy" {
    const copy = try solution.clone(gpa, &sample);
    defer solution.destroy(gpa, copy);
    try expectSameShape(&sample, copy);
    try std.testing.expectEqual(@as(i64, -60), try solution.eval(copy));
}

test "clone of a single number" {
    const copy = try solution.clone(gpa, &seven);
    defer solution.destroy(gpa, copy);
    try std.testing.expectEqual(@as(i64, 7), copy.number);
}

fn cloneScenario(allocator: std.mem.Allocator) !void {
    const copy = try solution.clone(allocator, &sample);
    defer solution.destroy(allocator, copy);
    try std.testing.expectEqual(@as(i64, -60), try solution.eval(copy));
}

test "clone leaks nothing under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, cloneScenario, .{});
}
