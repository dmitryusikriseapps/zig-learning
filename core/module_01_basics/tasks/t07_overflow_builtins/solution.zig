/// Returns whether `a + b` overflows `u32`.
pub fn addOverflows(a: u32, b: u32) bool {
    const ov = @addWithOverflow(a, b);
    const ov_bit = ov[1];

    return ov_bit != 0;
}

/// Returns whether `a * b` overflows `i32`.
pub fn mulOverflows(a: i32, b: i32) bool {
    const ov = @mulWithOverflow(a, b);
    const ov_bit = ov[1];

    return ov_bit != 0;
}

/// Returns whether `value << amount` shifts out a `1` bit.
pub fn shlOverflows(value: u8, amount: u3) bool {
    const ov = @shlWithOverflow(value, amount);
    const ov_bit = ov[1];

    return ov_bit != 0;
}

/// Returns the carry out of `a + b + carry_in`.
pub fn carryOut(a: u64, b: u64, carry_in: u1) u1 {
    const ov1 = @addWithOverflow(a, b);
    const ov1_res = ov1[0];
    const ov2 = @addWithOverflow(ov1_res, carry_in);
    const ov1_bit = ov1[1];
    const ov2_bit = ov2[1];

    return ov1_bit | ov2_bit;
}

/// Returns `a_high:a_low + b_high:b_low`, wrapping modulo 2^128.
pub fn add128(a_high: u64, a_low: u64, b_high: u64, b_low: u64) u128 {
    const low_ov = @addWithOverflow(a_low, b_low);
    const low_ov_res = low_ov[0];
    const low_ov_bit = low_ov[1];
    const high_ov = @addWithOverflow(a_high, b_high);
    const high_ov_res = high_ov[0];
    const high_cr_ov = @addWithOverflow(high_ov_res, low_ov_bit);
    const high_cr_ov_res = high_cr_ov[0];

    return (@as(u128, high_cr_ov_res) << 64) | low_ov_res;
}
