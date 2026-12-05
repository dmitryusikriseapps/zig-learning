const math = @import("std").math;

/// Returns `celsius * 9 / 5 + 32`.
pub fn celsiusToFahrenheit(celsius: f32) f32 {
    return celsius * 9 / 5 + 32;
}

/// Returns the arithmetic mean of `a`, `b` and `c`.
pub fn mean3(a: i32, b: i32, c: i32) f64 {
    const a_f: f64 = @floatFromInt(a);
    const b_f: f64 = @floatFromInt(b);
    const c_f: f64 = @floatFromInt(c);

    return (a_f + b_f + c_f) / 3;
}

/// Returns `value` rounded to the nearest integer, with halfway cases rounded away from zero.
pub fn roundToInt(value: f64) i64 {
    return @round(value);
}

/// Returns `value` minus its integer part.
pub fn fractionalPart(value: f64) f64 {
    return value - @trunc(value);
}

/// Returns whether `value` is NaN.
pub fn isNotANumber(value: f64) bool {
    return math.isNan(value);
}

/// Returns the `f16` nearest to `value`.
pub fn toHalf(value: f64) f16 {
    const half: f16 = @floatCast(value);

    return half;
}
