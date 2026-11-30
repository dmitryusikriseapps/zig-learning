/// Returns `level + delta`, clamped to `127`.
pub fn raiseVolume(level: u7, delta: u7) u7 {
    _ = level;
    _ = delta;
    @panic("TODO");
}

/// Returns `level - delta`, clamped to `0`.
pub fn lowerVolume(level: u7, delta: u7) u7 {
    _ = level;
    _ = delta;
    @panic("TODO");
}

/// Returns `sample * gain`, clamped to the `i16` range.
pub fn amplify(sample: i16, gain: i16) i16 {
    _ = sample;
    _ = gain;
    @panic("TODO");
}

/// Returns `value` shifted left by `amount` bits, clamped to `65535`.
pub fn shiftLeftSaturating(value: u16, amount: u4) u16 {
    _ = value;
    _ = amount;
    @panic("TODO");
}

/// Returns `balance - amount`, clamped to the `i32` range.
pub fn withdraw(balance: i32, amount: i32) i32 {
    _ = balance;
    _ = amount;
    @panic("TODO");
}
