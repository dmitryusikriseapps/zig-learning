/// Returns a pointer to the first element equal to `value`, or `null`.
pub fn findFirst(items: []i32, value: i32) ?*i32 {
    _ = items;
    _ = value;
    @panic("TODO");
}

/// Returns a pointer to the first largest element, or `null` for an empty slice.
pub fn findMax(items: []i32) ?*i32 {
    _ = items;
    @panic("TODO");
}

/// Writes `new` into the first element equal to `old` and returns whether one was found.
pub fn replaceFirst(items: []i32, old: i32, new: i32) bool {
    _ = items;
    _ = old;
    _ = new;
    @panic("TODO");
}

/// Returns the value `ptr` points to, or `default` when `ptr` is `null`.
pub fn valueOr(ptr: ?*const i32, default: i32) i32 {
    _ = ptr;
    _ = default;
    @panic("TODO");
}

/// Sets the value `ptr` points to to `0`; does nothing when `ptr` is `null`.
pub fn resetIfPresent(ptr: ?*i32) void {
    _ = ptr;
    @panic("TODO");
}
