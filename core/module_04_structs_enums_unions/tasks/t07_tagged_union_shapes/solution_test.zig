const std = @import("std");
const solution = @import("solution.zig");
const Shape = solution.Shape;

const tolerance = 1e-9;
const unit_circle = Shape{ .circle = 1 };
const two_by_three = Shape{ .rectangle = .{ .width = 2, .height = 3 } };
const right_triangle = Shape{ .triangle = .{ .a = 3, .b = 4, .c = 5 } };

test "kind returns the active tag" {
    try std.testing.expectEqual(solution.Kind.circle, unit_circle.kind());
    try std.testing.expectEqual(solution.Kind.rectangle, two_by_three.kind());
    try std.testing.expectEqual(solution.Kind.triangle, right_triangle.kind());
}

test "area of each kind" {
    try std.testing.expectApproxEqAbs(std.math.pi, unit_circle.area(), tolerance);
    try std.testing.expectApproxEqAbs(@as(f64, 6), two_by_three.area(), tolerance);
    try std.testing.expectApproxEqAbs(@as(f64, 6), right_triangle.area(), tolerance);
}

test "area of degenerate shapes is zero" {
    try std.testing.expectEqual(@as(f64, 0), (Shape{ .circle = 0 }).area());
    try std.testing.expectApproxEqAbs(@as(f64, 0), (Shape{ .triangle = .{ .a = 1, .b = 2, .c = 3 } }).area(), tolerance);
}

test "perimeter of each kind" {
    try std.testing.expectApproxEqAbs(2 * std.math.pi, unit_circle.perimeter(), tolerance);
    try std.testing.expectApproxEqAbs(@as(f64, 10), two_by_three.perimeter(), tolerance);
    try std.testing.expectApproxEqAbs(@as(f64, 12), right_triangle.perimeter(), tolerance);
}

test "scaled keeps the kind and scales lengths" {
    try std.testing.expectEqual(Shape{ .circle = 2 }, unit_circle.scaled(2));
    try std.testing.expectEqual(Shape{ .rectangle = .{ .width = 1, .height = 1.5 } }, two_by_three.scaled(0.5));
    try std.testing.expectEqual(Shape{ .triangle = .{ .a = 6, .b = 8, .c = 10 } }, right_triangle.scaled(2));
}

test "scaled multiplies the area by the square of the factor" {
    try std.testing.expectApproxEqAbs(@as(f64, 24), right_triangle.scaled(2).area(), tolerance);
    try std.testing.expectApproxEqAbs(4 * std.math.pi, unit_circle.scaled(2).area(), tolerance);
}

test "totalArea sums all shapes" {
    try std.testing.expectApproxEqAbs(12 + std.math.pi, solution.totalArea(&.{ unit_circle, two_by_three, right_triangle }), tolerance);
}

test "totalArea of no shapes is zero" {
    try std.testing.expectEqual(@as(f64, 0), solution.totalArea(&.{}));
}

test "largest picks the greatest area" {
    try std.testing.expectEqual(Shape{ .circle = 2 }, solution.largest(&.{ two_by_three, .{ .circle = 2 }, right_triangle }).?);
}

test "largest keeps the first shape on ties" {
    try std.testing.expectEqual(two_by_three, solution.largest(&.{ two_by_three, right_triangle }).?);
    try std.testing.expectEqual(right_triangle, solution.largest(&.{ right_triangle, two_by_three }).?);
}

test "largest of no shapes is null" {
    try std.testing.expectEqual(@as(?Shape, null), solution.largest(&.{}));
}
