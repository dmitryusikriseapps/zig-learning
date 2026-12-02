/// Sum of every amount passed to `record` since the last `reset`.
pub var total: u64 = 0;

/// Number of `record` calls since the last `reset`.
pub var count: u32 = 0;

/// Most recent amount passed to `record`; `undefined` until the first `record` after a `reset`.
pub var last: u32 = undefined;

/// Adds `amount` to `total`, increments `count`, stores `amount` in `last` and returns the new `total`.
pub fn record(amount: u32) u64 {
    total += amount;
    count += 1;
    last = amount;

    return total;
}

/// Sets `total` and `count` to `0` and `last` to `undefined`.
pub fn reset() void {
    total = 0;
    count = 0;
    last = undefined;
}
