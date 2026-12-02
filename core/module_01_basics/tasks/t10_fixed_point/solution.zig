const math = @import("std").math;

/// Signed Q16.16 fixed-point number: a real number `x` is stored as `x * 65536`.
pub const Fixed = i32;

/// Number of fractional bits of `Fixed`.
pub const fraction_bits = 16;

/// Returns `value` as `Fixed`.
pub fn fromInt(value: i16) Fixed {
    const valueF: Fixed = @as(Fixed, value);

    return valueF << fraction_bits;
}

/// Returns the integer part of `value`, rounded toward negative infinity.
pub fn toInt(value: Fixed) i16 {
    return @intCast(value >> fraction_bits);
}

/// Returns the `Fixed` nearest to `value`, with halfway cases rounded away from zero.
pub fn fromFloat(value: f64) Fixed {
    const valueM: f64 = value * 65536.0;
    const valueR: f64 = @round(valueM);

    return @intFromFloat(valueR);
}

/// Returns the exact real value of `value`.
pub fn toFloat(value: Fixed) f64 {
    const valueF: f64 = @floatFromInt(value);

    return valueF / 65536.0;
}

/// Returns `a + b`, clamped to the `Fixed` range.
pub fn add(a: Fixed, b: Fixed) Fixed {
    return a +| b;
}

/// Returns `a * b` rounded toward negative infinity, clamped to the `Fixed` range.
pub fn mul(a: Fixed, b: Fixed) Fixed {
    const wide = @as(i64, a) * b;
    const shifted = wide >> fraction_bits;

    return @intCast(math.clamp(shifted, math.minInt(Fixed), math.maxInt(Fixed)));
}

/// Returns `a / b` rounded toward zero. Callers guarantee `b != 0` and that the result fits in `Fixed`.
pub fn div(a: Fixed, b: Fixed) Fixed {
    const wide = @as(i64, a) << fraction_bits;

    return @intCast(@divTrunc(wide, b));
}
