/// Returns the number of days from `day` (`1` is Monday) until Saturday, or `0` on the weekend.
pub fn daysUntilWeekend(day: u3) u3 {
    if (day == 0) unreachable;
    if (day > 5) return 0;

    return 6 - day;
}

/// Returns the value of the hexadecimal digit `c`.
pub fn hexDigitValue(c: u8) u4 {
    return switch (c) {
        '0'...'9' => @intCast(c - '0'),
        'a'...'f' => @intCast(c - 'a' + 10),
        'A'...'F' => @intCast(c - 'A' + 10),
        else => unreachable,
    };
}

/// Returns the smallest divisor of `n` greater than `1`. Callers guarantee `n >= 2`.
pub fn smallestFactor(n: u32) u32 {
    if (n < 2) unreachable;

    var div: u32 = 2;

    while (@as(u64, div) * div <= n) : (div += 1) {
        if (n % div == 0) {
            return div;
        }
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
