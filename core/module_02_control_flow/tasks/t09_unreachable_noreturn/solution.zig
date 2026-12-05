/// Returns the number of days from `day` (`1` is Monday) until Saturday, or `0` on the weekend.
pub fn daysUntilWeekend(day: u3) u3 {
    if (day == 0) unreachable;
    if (day > 5) return 0;

    return 6 - day;
}

/// Returns the value of the hexadecimal digit `c`.
pub fn hexDigitValue(c: u8) u4 {
    return switch (c) {
        '0' => 0,
        '1' => 1,
        '2' => 2,
        '3' => 3,
        '4' => 4,
        '5' => 5,
        '6' => 6,
        '7' => 7,
        '8' => 8,
        '9' => 9,
        'A', 'a' => 10,
        'B', 'b' => 11,
        'C', 'c' => 12,
        'D', 'd' => 13,
        'E', 'e' => 14,
        'F', 'f' => 15,
        else => unreachable,
    };
}

/// Returns the smallest divisor of `n` greater than `1`. Callers guarantee `n >= 2`.
pub fn smallestFactor(n: u32) u32 {
    if (n < 2) {
        unreachable;
    }
    
    var div: u32 = 2;

    while (@as(u64, div) * div <= n) {
        if (n % div == 0) {
            return div;
        }

        div += 1;
    }

    return n;
}

/// Panics with the message `"halt"`.
pub fn halt() noreturn {
    @panic("halt");
}

/// Returns `a / b`; calls `halt` when `b` is `0`.
pub fn divide(a: u32, b: u32) u32 {
    if (b == 0) {
        halt();
    }

    return a / b;
}
