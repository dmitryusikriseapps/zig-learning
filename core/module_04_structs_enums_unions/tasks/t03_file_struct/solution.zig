const Counter = @This();

/// Current count.
value: u32 = 0,

/// Largest value the counter can reach.
limit: u32,

/// Returns a counter with `value` `0` and the given `limit`.
pub fn init(limit: u32) Counter {
    return .{
        .limit = limit,
    };
}

/// Adds `1` to `value` and returns `true`, or returns `false` when `value == limit`.
pub fn increment(self: *Counter) bool {
    if (self.value == self.limit) {
        return false;
    } else {
        self.value += 1;

        return true;
    }
}

/// Adds `amount` to `value`, stopping at `limit`, and returns the part of `amount` that did not fit.
pub fn add(self: *Counter, amount: u32) u32 {
    const free_space = self.limit - self.value;

    if (amount > free_space) {
        self.value = self.limit;

        return amount - free_space;
    } else {
        self.value += amount;

        return 0;
    }
}

/// Returns `limit - value`.
pub fn remaining(self: Counter) u32 {
    return self.limit - self.value;
}

/// Sets `value` to `0`.
pub fn reset(self: *Counter) void {
    self.value = 0;
}
