const std = @import("std");
const solution = @import("solution.zig");

const sample = [3][3]i32{
    .{ 1, 2, 3 },
    .{ 4, 5, 6 },
    .{ 7, 8, 9 },
};

test "identity has ones on the diagonal" {
    const expected = [3][3]i32{
        .{ 1, 0, 0 },
        .{ 0, 1, 0 },
        .{ 0, 0, 1 },
    };
    try std.testing.expectEqual(expected, solution.identity());
}

test "transpose swaps rows and columns" {
    const expected = [3][3]i32{
        .{ 1, 4, 7 },
        .{ 2, 5, 8 },
        .{ 3, 6, 9 },
    };
    try std.testing.expectEqual(expected, solution.transpose(sample));
}

test "transpose twice returns the original" {
    try std.testing.expectEqual(sample, solution.transpose(solution.transpose(sample)));
}

test "transposeRect changes the shape" {
    const m = [2][3]i32{
        .{ 1, 2, 3 },
        .{ 4, 5, 6 },
    };
    const expected = [3][2]i32{
        .{ 1, 4 },
        .{ 2, 5 },
        .{ 3, 6 },
    };
    try std.testing.expectEqual(expected, solution.transposeRect(m));
}

test "multiply computes the matrix product" {
    const b = [3][3]i32{
        .{ 0, 1, 0 },
        .{ 1, 0, 0 },
        .{ 0, 0, 2 },
    };
    const expected = [3][3]i32{
        .{ 2, 1, 6 },
        .{ 5, 4, 12 },
        .{ 8, 7, 18 },
    };
    try std.testing.expectEqual(expected, solution.multiply(sample, b));
}

test "multiply by the identity keeps the matrix" {
    try std.testing.expectEqual(sample, solution.multiply(sample, solution.identity()));
    try std.testing.expectEqual(sample, solution.multiply(solution.identity(), sample));
}

test "multiply is not commutative" {
    const a = [3][3]i32{
        .{ 1, 1, 0 },
        .{ 0, 1, 0 },
        .{ 0, 0, 1 },
    };
    try std.testing.expect(!std.meta.eql(solution.multiply(a, sample), solution.multiply(sample, a)));
}

test "trace sums the diagonal" {
    try std.testing.expectEqual(@as(i32, 15), solution.trace(sample));
    try std.testing.expectEqual(@as(i32, 3), solution.trace(solution.identity()));
}

test "rowSums sums each row" {
    try std.testing.expectEqual([3]i32{ 6, 15, 24 }, solution.rowSums(sample));
    try std.testing.expectEqual([3]i32{ 0, 0, 0 }, solution.rowSums(.{ .{ -1, 0, 1 }, .{ 0, 0, 0 }, .{ 5, -10, 5 } }));
}
