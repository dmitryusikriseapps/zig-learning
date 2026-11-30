/// Returns whether `a + b` overflows `u32`.
pub fn addOverflows(a: u32, b: u32) bool {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns whether `a * b` overflows `i32`.
pub fn mulOverflows(a: i32, b: i32) bool {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns whether `value << amount` shifts out a `1` bit.
pub fn shlOverflows(value: u8, amount: u3) bool {
    _ = value;
    _ = amount;
    @panic("TODO");
}

/// Returns the carry out of `a + b + carry_in`.
pub fn carryOut(a: u64, b: u64, carry_in: u1) u1 {
    _ = a;
    _ = b;
    _ = carry_in;
    @panic("TODO");
}

/// Returns `a_high:a_low + b_high:b_low`, wrapping modulo 2^128.
pub fn add128(a_high: u64, a_low: u64, b_high: u64, b_low: u64) u128 {
    _ = a_high;
    _ = a_low;
    _ = b_high;
    _ = b_low;
    @panic("TODO");
}
