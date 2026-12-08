const math = @import("std").math;

/// Errors returned by the checked arithmetic functions.
pub const MathError = error{ Overflow, DivisionByZero };

/// Returns `a + b`, or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedAdd(a: i32, b: i32) MathError!i32 {
    const ov = @addWithOverflow(a, b);

    return if (ov[1] != 0) MathError.Overflow else ov[0];
}

/// Returns `a - b`, or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedSub(a: i32, b: i32) MathError!i32 {
    const ov = @subWithOverflow(a, b);

    return if (ov[1] != 0) MathError.Overflow else ov[0];
}

/// Returns `a * b`, or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedMul(a: i32, b: i32) MathError!i32 {
    const ov = @mulWithOverflow(a, b);

    return if (ov[1] != 0) MathError.Overflow else ov[0];
}

/// Returns `a / b` rounded toward zero, `error.DivisionByZero` when `b == 0`,
/// or `error.Overflow` when the result does not fit in `i32`.
pub fn checkedDiv(a: i32, b: i32) MathError!i32 {
    return if (b == 0)
        MathError.DivisionByZero
    else if (a == math.minInt(i32) and b == -1)
        MathError.Overflow
    else
        @divTrunc(a, b);
}

/// Returns `base` raised to `exponent`, or `error.Overflow` as soon as an intermediate product does not fit in `i32`.
pub fn checkedPow(base: i32, exponent: u32) MathError!i32 {
    if (exponent == 0) {
        return 1;
    } else if (exponent == 1) {
        return base;
    }

    var res: i32 = base;

    for (1..exponent) |_| {
        const ov = @mulWithOverflow(res, base);

        if (ov[1] != 0) {
            return MathError.Overflow;
        } else {
            res = ov[0];
        }
    }

    return res;
}
