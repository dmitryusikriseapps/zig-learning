/// Returns `-1` for negative values, `0` for zero and `1` for positive values.
pub fn sign(value: i32) i2 {
    return if (value < 0) -1 else if (value == 0) 0 else 1;
}

/// Returns `value` limited to the range `low..high` inclusive. Callers guarantee `low <= high`.
pub fn clamp(value: i32, low: i32, high: i32) i32 {
    return if (value <= low) low else if (value >= high) high else value;
}

/// Returns the largest of `a`, `b` and `c`.
pub fn max3(a: i32, b: i32, c: i32) i32 {
    return if (a > b and a > c) a else if (b > c) b else c;
}

/// Returns the distance between `a` and `b`.
pub fn absDiff(a: u32, b: u32) u32 {
    return if (a > b) a - b else b - a;
}

/// Returns whether `year` is a Gregorian leap year.
pub fn isLeapYear(year: u32) bool {
    return (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0);
}
