const std = @import("std");
const solution = @import("solution.zig");

const inf = std.math.inf(f32);
const nan = std.math.nan(f32);
const min_subnormal = std.math.floatTrueMin(f32);
const max_finite = std.math.floatMax(f32);

test "toBits splits a float into its fields" {
    try std.testing.expectEqual(32, @bitSizeOf(solution.F32Bits));
    try std.testing.expectEqual(0, @bitOffsetOf(solution.F32Bits, "mantissa"));
    try std.testing.expectEqual(23, @bitOffsetOf(solution.F32Bits, "exponent"));
    try std.testing.expectEqual(31, @bitOffsetOf(solution.F32Bits, "negative"));
    const one = solution.toBits(1.0);
    try std.testing.expectEqual(@as(u23, 0), one.mantissa);
    try std.testing.expectEqual(@as(u8, 127), one.exponent);
    try std.testing.expect(!one.negative);
    const minus_six = solution.toBits(-6.0);
    try std.testing.expectEqual(@as(u23, 0x40_0000), minus_six.mantissa);
    try std.testing.expectEqual(@as(u8, 129), minus_six.exponent);
    try std.testing.expect(minus_six.negative);
}

test "fromBits builds a float from its fields" {
    try std.testing.expectEqual(@as(f32, 0.75), solution.fromBits(.{ .mantissa = 0x40_0000, .exponent = 126, .negative = false }));
    try std.testing.expectEqual(@as(f32, -2.0), solution.fromBits(.{ .mantissa = 0, .exponent = 128, .negative = true }));
    try std.testing.expectEqual(min_subnormal, solution.fromBits(.{ .mantissa = 1, .exponent = 0, .negative = false }));
}

test "toBits and fromBits round-trip" {
    for ([_]f32{ 0.1, -123.456, max_finite, min_subnormal, -inf }) |value| {
        try std.testing.expectEqual(value, solution.fromBits(solution.toBits(value)));
    }
}

test "classify reports every category" {
    try std.testing.expectEqual(solution.Class.zero, solution.classify(0.0));
    try std.testing.expectEqual(solution.Class.zero, solution.classify(-0.0));
    try std.testing.expectEqual(solution.Class.subnormal, solution.classify(min_subnormal));
    try std.testing.expectEqual(solution.Class.subnormal, solution.classify(-1.0e-40));
    try std.testing.expectEqual(solution.Class.normal, solution.classify(1.5));
    try std.testing.expectEqual(solution.Class.normal, solution.classify(-max_finite));
    try std.testing.expectEqual(solution.Class.infinite, solution.classify(inf));
    try std.testing.expectEqual(solution.Class.infinite, solution.classify(-inf));
    try std.testing.expectEqual(solution.Class.nan, solution.classify(nan));
}

test "negate flips only the sign bit" {
    try std.testing.expectEqual(@as(f32, -3.5), solution.negate(3.5));
    try std.testing.expectEqual(@as(f32, 3.5), solution.negate(-3.5));
    try std.testing.expect(std.math.signbit(solution.negate(0.0)));
    try std.testing.expect(!std.math.signbit(solution.negate(-0.0)));
    try std.testing.expectEqual(-inf, solution.negate(inf));
    const negated_nan = solution.negate(nan);
    try std.testing.expect(std.math.isNan(negated_nan));
    try std.testing.expect(std.math.signbit(negated_nan) != std.math.signbit(nan));
}

test "scaleByPowerOfTwo changes the exponent of normal values" {
    try std.testing.expectEqual(@as(?f32, 12.0), solution.scaleByPowerOfTwo(3.0, 2));
    try std.testing.expectEqual(@as(?f32, -0.375), solution.scaleByPowerOfTwo(-3.0, -3));
    try std.testing.expectEqual(@as(?f32, 1.0), solution.scaleByPowerOfTwo(1.0, 0));
    try std.testing.expectEqual(@as(?f32, std.math.floatMin(f32)), solution.scaleByPowerOfTwo(1.0, -126));
    try std.testing.expectEqual(@as(?f32, 0x1p127), solution.scaleByPowerOfTwo(1.0, 127));
}

test "scaleByPowerOfTwo returns null outside the normal range" {
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(1.0, -127));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(1.0, 128));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(max_finite, 1));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(1.0, 1000));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(1.0, -1000));
}

test "scaleByPowerOfTwo returns null for values that are not normal" {
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(0.0, 1));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(min_subnormal, 1));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(inf, -1));
    try std.testing.expectEqual(@as(?f32, null), solution.scaleByPowerOfTwo(nan, 0));
}

test "nextUp steps to the next representable value" {
    try std.testing.expectEqual(@as(f32, 1.0 + std.math.floatEps(f32)), solution.nextUp(1.0));
    try std.testing.expectEqual(@as(f32, -1.0 + std.math.floatEps(f32) / 2.0), solution.nextUp(-1.0));
    try std.testing.expectEqual(std.math.floatMin(f32), solution.nextUp(std.math.floatMin(f32) - min_subnormal));
    try std.testing.expectEqual(inf, solution.nextUp(max_finite));
    try std.testing.expectEqual(-max_finite, solution.nextUp(-inf));
}

test "nextUp handles zeros, the smallest values and special values" {
    try std.testing.expectEqual(min_subnormal, solution.nextUp(0.0));
    try std.testing.expectEqual(min_subnormal, solution.nextUp(-0.0));
    try std.testing.expectEqual(@as(f32, 2.0 * min_subnormal), solution.nextUp(min_subnormal));
    const up_from_negative = solution.nextUp(-min_subnormal);
    try std.testing.expectEqual(@as(f32, 0.0), up_from_negative);
    try std.testing.expect(std.math.signbit(up_from_negative));
    try std.testing.expectEqual(inf, solution.nextUp(inf));
    try std.testing.expect(std.math.isNan(solution.nextUp(nan)));
}
