/// The fields of an IEEE 754 single-precision float, from the least significant bit.
pub const F32Bits = packed struct(u32) {
    mantissa: u23,
    exponent: u8,
    negative: bool,
};

/// The category of a float value.
pub const Class = enum { zero, subnormal, normal, infinite, nan };

/// Returns the fields of `value`.
pub fn toBits(value: f32) F32Bits {
    _ = value;
    @panic("TODO");
}

/// Returns the float with the fields `bits`.
pub fn fromBits(bits: F32Bits) f32 {
    _ = bits;
    @panic("TODO");
}

/// Returns the category of `value`.
pub fn classify(value: f32) Class {
    _ = value;
    @panic("TODO");
}

/// Returns `value` with its sign bit flipped.
pub fn negate(value: f32) f32 {
    _ = value;
    @panic("TODO");
}

/// Returns `value * 2^n` for a normal `value` by changing only the exponent field, or `null`.
pub fn scaleByPowerOfTwo(value: f32, n: i16) ?f32 {
    _ = value;
    _ = n;
    @panic("TODO");
}

/// Returns the smallest float greater than `value`.
pub fn nextUp(value: f32) f32 {
    _ = value;
    @panic("TODO");
}
