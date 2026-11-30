/// Decimal digits recorded by `appendDigit`.
pub var trace: u64 = 0;

/// Sets `trace` to `trace * 10 + digit`. Callers guarantee `digit <= 9`.
pub fn appendDigit(digit: u4) void {
    _ = digit;
    @panic("TODO");
}

/// Sets `trace` to `0`.
pub fn resetTrace() void {
    @panic("TODO");
}

/// Defers appending `1`, `2` and `3`, then appends `4`.
pub fn reverseOrder() void {
    @panic("TODO");
}

/// Appends `1`, defers `2` and appends `3` in an inner block, then appends `4`.
pub fn scopedDefer() void {
    @panic("TODO");
}

/// Defers `9`; returns `0` for `0`; otherwise defers `8`, appends `1` and returns `value * 2`.
pub fn earlyReturn(value: u16) u32 {
    _ = value;
    @panic("TODO");
}

/// Runs `count` iterations that each defer `1` and append `2`.
pub fn loopDefer(count: u3) void {
    _ = count;
    @panic("TODO");
}

/// Defers appending a local `digit` initialized to `1`, sets it to `7`, then appends `3`.
pub fn deferReadsLatest() void {
    @panic("TODO");
}
