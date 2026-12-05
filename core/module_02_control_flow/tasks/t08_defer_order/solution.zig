/// Decimal digits recorded by `appendDigit`.
pub var trace: u64 = 0;

/// Sets `trace` to `trace * 10 + digit`. Callers guarantee `digit <= 9`.
pub fn appendDigit(digit: u4) void {
    trace = trace * 10 + digit;
}

/// Sets `trace` to `0`.
pub fn resetTrace() void {
    trace = 0;
}

/// Defers appending `1`, `2` and `3`, then appends `4`.
pub fn reverseOrder() void {
    defer appendDigit(1);
    defer appendDigit(2);
    defer appendDigit(3);
    appendDigit(4);
}

/// Appends `1`, defers `2` and appends `3` in an inner block, then appends `4`.
pub fn scopedDefer() void {
    appendDigit(1);

    {
        defer appendDigit(2);
        appendDigit(3);
    }

    appendDigit(4);
}

/// Defers `9`; returns `0` for `0`; otherwise defers `8`, appends `1` and returns `value * 2`.
pub fn earlyReturn(value: u16) u32 {
    defer appendDigit(9);

    if (value == 0) {
        return value;
    } else {
        defer appendDigit(8);
        appendDigit(1);

        return @as(u32, value) * 2;
    }
}

/// Runs `count` iterations that each defer `1` and append `2`.
pub fn loopDefer(count: u3) void {
    for (0..count) |value| {
        _ = value;
        defer appendDigit(1);
        appendDigit(2);
    }
}

/// Defers appending a local `digit` initialized to `1`, sets it to `7`, then appends `3`.
pub fn deferReadsLatest() void {
    var digit: u4 = 1;

    defer appendDigit(digit);

    digit = 7;

    appendDigit(3);
}
