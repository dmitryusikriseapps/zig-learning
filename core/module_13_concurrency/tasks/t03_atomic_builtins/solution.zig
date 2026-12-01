const std = @import("std");

/// Hands out increasing ids starting at 1, safe to call from any thread.
pub const IdGenerator = struct {
    next: u32 = 1,

    /// Returns a new id.
    pub fn take(self: *IdGenerator) u32 {
        _ = self;
        @panic("TODO");
    }
};

/// A busy-waiting mutual exclusion lock.
pub const SpinLock = struct {
    locked: bool = false,

    /// Takes the lock if it is free and returns whether it did.
    pub fn tryLock(self: *SpinLock) bool {
        _ = self;
        @panic("TODO");
    }

    /// Spins until the lock is taken.
    pub fn lock(self: *SpinLock) void {
        _ = self;
        @panic("TODO");
    }

    /// Releases the lock.
    pub fn unlock(self: *SpinLock) void {
        _ = self;
        @panic("TODO");
    }

    /// Returns whether the lock is currently held.
    pub fn isLocked(self: *const SpinLock) bool {
        _ = self;
        @panic("TODO");
    }
};

/// Atomically adds `amount` to `value.*` unless the sum overflows or exceeds `cap`, and returns whether it did.
pub fn addCapped(value: *u32, amount: u32, cap: u32) bool {
    _ = value;
    _ = amount;
    _ = cap;
    @panic("TODO");
}
