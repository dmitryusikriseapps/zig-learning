/// Returns whether `a + b` overflows `u32`.
pub fn addOverflows(a: u32, b: u32) bool {
    const ov = @addWithOverflow(a, b);
    const ovBit = ov[1];

    return ovBit != 0;
}

/// Returns whether `a * b` overflows `i32`.
pub fn mulOverflows(a: i32, b: i32) bool {
    const ov = @mulWithOverflow(a, b);
    const ovBit = ov[1];

    return ovBit != 0;
}

/// Returns whether `value << amount` shifts out a `1` bit.
pub fn shlOverflows(value: u8, amount: u3) bool {
    const ov = @shlWithOverflow(value, amount);
    const ovBit = ov[1];

    return ovBit != 0;
}

/// Returns the carry out of `a + b + carry_in`.
pub fn carryOut(a: u64, b: u64, carry_in: u1) u1 {
    const ov1 = @addWithOverflow(a, b);
    const ov1Res = ov1[0];
    const ov2 = @addWithOverflow(ov1Res, carry_in);
    const ov1Bit = ov1[1];
    const ov2Bit = ov2[1];

    return ov1Bit | ov2Bit;
}

/// Returns `a_high:a_low + b_high:b_low`, wrapping modulo 2^128.
pub fn add128(a_high: u64, a_low: u64, b_high: u64, b_low: u64) u128 {
    const lowOv = @addWithOverflow(a_low, b_low);
    const lowOvRes = lowOv[0];
    const lowOvBit = lowOv[1];
    const highOv = @addWithOverflow(a_high, b_high);
    const highOvRes = highOv[0];
    const highCrOv = @addWithOverflow(highOvRes, lowOvBit);
    const highCrOvRes = highCrOv[0];

    return (@as(u128, highCrOvRes) << 64) | lowOvRes;
}
