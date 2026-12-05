/// Returns the least significant byte of `value`.
pub fn lowByte(value: u32) u8 {
    return @truncate(value);
}

/// Returns `value` as `u16`. Callers guarantee `value` fits in `u16`.
pub fn narrow(value: u64) u16 {
    const v_nar: u16 = @intCast(value);

    return v_nar;
}

/// Returns the `i16` with the same bit pattern as `value`.
pub fn asSigned(value: u16) i16 {
    const v_sign: i16 = @bitCast(value);

    return v_sign;
}

/// Returns the IEEE-754 bit pattern of `value`.
pub fn floatBits(value: f32) u32 {
    return @bitCast(value);
}

/// Returns the `f32` whose IEEE-754 bit pattern is `bits`.
pub fn fromFloatBits(bits: u32) f32 {
    return @bitCast(bits);
}

/// Returns `1` for `true` and `0` for `false`.
pub fn boolToBit(flag: bool) u1 {
    return @bitCast(flag);
}

/// Returns the number of `true` arguments.
pub fn countTrue(a: bool, b: bool, c: bool) u2 {
    const a_true: u1 = @bitCast(a);
    const b_true: u1 = @bitCast(b);
    const c_true: u1 = @bitCast(c);

    return @as(u2, a_true) + b_true + c_true;
}
