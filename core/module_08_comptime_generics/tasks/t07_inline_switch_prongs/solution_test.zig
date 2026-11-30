const std = @import("std");
const solution = @import("solution.zig");

test "maxForWidth returns the maximum of each width" {
    try std.testing.expectEqual(@as(u64, 255), solution.maxForWidth(.byte));
    try std.testing.expectEqual(@as(u64, 65_535), solution.maxForWidth(.half));
    try std.testing.expectEqual(@as(u64, 4_294_967_295), solution.maxForWidth(.word));
    try std.testing.expectEqual(@as(u64, 18_446_744_073_709_551_615), solution.maxForWidth(.double));
}

test "maxForWidth works with a runtime width" {
    var width: solution.Width = .byte;
    width = .word;
    try std.testing.expectEqual(@as(u64, 4_294_967_295), solution.maxForWidth(width));
}

test "truncateTo keeps the low bits" {
    try std.testing.expectEqual(@as(u64, 0xEF), solution.truncateTo(.byte, 0x1234_5678_90AB_CDEF));
    try std.testing.expectEqual(@as(u64, 0xCDEF), solution.truncateTo(.half, 0x1234_5678_90AB_CDEF));
    try std.testing.expectEqual(@as(u64, 0x90AB_CDEF), solution.truncateTo(.word, 0x1234_5678_90AB_CDEF));
    try std.testing.expectEqual(@as(u64, 0x1234_5678_90AB_CDEF), solution.truncateTo(.double, 0x1234_5678_90AB_CDEF));
}

test "truncateTo keeps values that already fit" {
    try std.testing.expectEqual(@as(u64, 200), solution.truncateTo(.byte, 200));
    try std.testing.expectEqual(@as(u64, 0), solution.truncateTo(.half, 0x1_0000));
}

test "isZero detects numeric zero" {
    try std.testing.expect(solution.isZero(.{ .int = 0 }));
    try std.testing.expect(solution.isZero(.{ .uint = 0 }));
    try std.testing.expect(solution.isZero(.{ .float = 0 }));
    try std.testing.expect(solution.isZero(.{ .float = -0.0 }));
}

test "isZero rejects non-zero numbers" {
    try std.testing.expect(!solution.isZero(.{ .int = -1 }));
    try std.testing.expect(!solution.isZero(.{ .uint = 18_446_744_073_709_551_615 }));
    try std.testing.expect(!solution.isZero(.{ .float = 1e-300 }));
}

test "isZero treats false as zero" {
    try std.testing.expect(solution.isZero(.{ .boolean = false }));
    try std.testing.expect(!solution.isZero(.{ .boolean = true }));
}

test "toF64 converts numeric payloads" {
    try std.testing.expectEqual(@as(f64, -42), solution.toF64(.{ .int = -42 }));
    try std.testing.expectEqual(@as(f64, 42), solution.toF64(.{ .uint = 42 }));
    try std.testing.expectEqual(@as(f64, 2.5), solution.toF64(.{ .float = 2.5 }));
}

test "toF64 converts extreme integers" {
    try std.testing.expectEqual(@as(f64, -9_223_372_036_854_775_808), solution.toF64(.{ .int = -9_223_372_036_854_775_808 }));
    try std.testing.expectEqual(@as(f64, 18_446_744_073_709_551_616.0), solution.toF64(.{ .uint = 18_446_744_073_709_551_615 }));
}

test "toF64 converts booleans" {
    try std.testing.expectEqual(@as(f64, 1), solution.toF64(.{ .boolean = true }));
    try std.testing.expectEqual(@as(f64, 0), solution.toF64(.{ .boolean = false }));
}
