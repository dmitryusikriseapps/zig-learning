/// Returns whether `a + b` overflows `u32`.
pub fn addOverflows(a: u32, b: u32) bool {
    return @addWithOverflow(a, b)[1] != 0;
}

/// Returns whether `a * b` overflows `i32`.
pub fn mulOverflows(a: i32, b: i32) bool {
    return @mulWithOverflow(a, b)[1] != 0;
}

/// Returns whether `value << amount` shifts out a `1` bit.
pub fn shlOverflows(value: u8, amount: u3) bool {
    return @shlWithOverflow(value, amount)[1] != 0;
}

/// Returns the carry out of `a + b + carry_in`.
pub fn carryOut(a: u64, b: u64, carry_in: u1) u1 {
    const sum = @addWithOverflow(a, b);
    const with_carry = @addWithOverflow(sum[0], carry_in);

    return sum[1] | with_carry[1];
}

/// Returns `a_high:a_low + b_high:b_low`, wrapping modulo 2^128.
pub fn add128(a_high: u64, a_low: u64, b_high: u64, b_low: u64) u128 {
    const low = @addWithOverflow(a_low, b_low);
    const high = a_high +% b_high +% low[1];

    return @as(u128, high) << 64 | low[0];
}
