/// Signed Q16.16 fixed-point number: a real number `x` is stored as `x * 65536`.
pub const Fixed = i32;

/// Number of fractional bits of `Fixed`.
pub const fraction_bits = 16;

/// Returns `value` as `Fixed`.
pub fn fromInt(value: i16) Fixed {
    _ = value;
    @panic("TODO");
}

/// Returns the integer part of `value`, rounded toward negative infinity.
pub fn toInt(value: Fixed) i16 {
    _ = value;
    @panic("TODO");
}

/// Returns the `Fixed` nearest to `value`, with halfway cases rounded away from zero.
pub fn fromFloat(value: f64) Fixed {
    _ = value;
    @panic("TODO");
}

/// Returns the exact real value of `value`.
pub fn toFloat(value: Fixed) f64 {
    _ = value;
    @panic("TODO");
}

/// Returns `a + b`, clamped to the `Fixed` range.
pub fn add(a: Fixed, b: Fixed) Fixed {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `a * b` rounded toward negative infinity, clamped to the `Fixed` range.
pub fn mul(a: Fixed, b: Fixed) Fixed {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `a / b` rounded toward zero. Callers guarantee `b != 0` and that the result fits in `Fixed`.
pub fn div(a: Fixed, b: Fixed) Fixed {
    _ = a;
    _ = b;
    @panic("TODO");
}
