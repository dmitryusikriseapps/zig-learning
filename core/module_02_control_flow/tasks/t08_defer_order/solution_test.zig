const std = @import("std");
const solution = @import("solution.zig");

test "appendDigit appends decimal digits" {
    solution.resetTrace();
    solution.appendDigit(4);
    solution.appendDigit(0);
    solution.appendDigit(9);
    try std.testing.expectEqual(@as(u64, 409), solution.trace);
}

test "resetTrace clears the trace" {
    solution.resetTrace();
    solution.appendDigit(5);
    solution.resetTrace();
    try std.testing.expectEqual(@as(u64, 0), solution.trace);
}

test "reverseOrder runs defers in reverse" {
    solution.resetTrace();
    solution.reverseOrder();
    try std.testing.expectEqual(@as(u64, 4321), solution.trace);
}

test "scopedDefer runs the defer at the end of the block" {
    solution.resetTrace();
    solution.scopedDefer();
    try std.testing.expectEqual(@as(u64, 1324), solution.trace);
}

test "earlyReturn runs only the defers already reached" {
    solution.resetTrace();
    try std.testing.expectEqual(@as(u32, 0), solution.earlyReturn(0));
    try std.testing.expectEqual(@as(u64, 9), solution.trace);
}

test "earlyReturn runs both defers on the normal path" {
    solution.resetTrace();
    try std.testing.expectEqual(@as(u32, 10), solution.earlyReturn(5));
    try std.testing.expectEqual(@as(u64, 189), solution.trace);
}

test "earlyReturn does not overflow u16" {
    solution.resetTrace();
    try std.testing.expectEqual(@as(u32, 131_070), solution.earlyReturn(65_535));
}

test "loopDefer runs the defer every iteration" {
    solution.resetTrace();
    solution.loopDefer(3);
    try std.testing.expectEqual(@as(u64, 212_121), solution.trace);
}

test "loopDefer with zero and maximum iterations" {
    solution.resetTrace();
    solution.loopDefer(0);
    try std.testing.expectEqual(@as(u64, 0), solution.trace);
    solution.loopDefer(7);
    try std.testing.expectEqual(@as(u64, 21_212_121_212_121), solution.trace);
}

test "deferReadsLatest uses the value at scope exit" {
    solution.resetTrace();
    solution.deferReadsLatest();
    try std.testing.expectEqual(@as(u64, 37), solution.trace);
}

test "calls accumulate in the trace" {
    solution.resetTrace();
    solution.deferReadsLatest();
    _ = solution.earlyReturn(0);
    try std.testing.expectEqual(@as(u64, 379), solution.trace);
}
