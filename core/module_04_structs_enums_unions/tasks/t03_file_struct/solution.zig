const Counter = @This();

/// Current count.
value: u32 = 0,

/// Largest value the counter can reach.
limit: u32,

/// Returns a counter with `value` `0` and the given `limit`.
pub fn init(limit: u32) Counter {
    _ = limit;
    @panic("TODO");
}

/// Adds `1` to `value` and returns `true`, or returns `false` when `value == limit`.
pub fn increment(self: *Counter) bool {
    _ = self;
    @panic("TODO");
}

/// Adds `amount` to `value`, stopping at `limit`, and returns the part of `amount` that did not fit.
pub fn add(self: *Counter, amount: u32) u32 {
    _ = self;
    _ = amount;
    @panic("TODO");
}

/// Returns `limit - value`.
pub fn remaining(self: Counter) u32 {
    _ = self;
    @panic("TODO");
}

/// Sets `value` to `0`.
pub fn reset(self: *Counter) void {
    _ = self;
    @panic("TODO");
}
