/// Errors returned by the checked arithmetic functions.
pub const MathError = error{ Overflow, DivisionByZero };

/// Returns `a + b`, or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedAdd(a: i32, b: i32) MathError!i32 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `a - b`, or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedSub(a: i32, b: i32) MathError!i32 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `a * b`, or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedMul(a: i32, b: i32) MathError!i32 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `a / b` rounded toward zero, `error.DivisionByZero` when `b == 0`,
/// or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedDiv(a: i32, b: i32) MathError!i32 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `base` raised to `exponent`, or `error.Overflow` as soon as an intermediate product does not fit in `i32`.
pub fn checkedPow(base: i32, exponent: u32) MathError!i32 {
    _ = base;
    _ = exponent;
    @panic("TODO");
}
