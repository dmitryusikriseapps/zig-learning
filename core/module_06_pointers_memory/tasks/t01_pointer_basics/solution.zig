/// Exchanges the values `a` and `b` point to.
pub fn swap(a: *i32, b: *i32) void {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Adds `1` to the value `counter` points to, wrapping from the largest `u32` to `0`.
pub fn increment(counter: *u32) void {
    _ = counter;
    @panic("TODO");
}

/// Adds the value `value` points to into the value `target` points to.
pub fn addInto(target: *i64, value: *const i64) void {
    _ = target;
    _ = value;
    @panic("TODO");
}

/// Reorders the two values so that `a.*` is less than or equal to `b.*`.
pub fn sortTwo(a: *i32, b: *i32) void {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns whether `a` and `b` point to the same variable.
pub fn isSameVariable(a: *const i32, b: *const i32) bool {
    _ = a;
    _ = b;
    @panic("TODO");
}
