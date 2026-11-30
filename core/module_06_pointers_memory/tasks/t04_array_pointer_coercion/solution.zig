/// Returns the sum of the four elements.
pub fn sumArray(array: *const [4]i32) i32 {
    _ = array;
    @panic("TODO");
}

/// Sets every element of `array` to `0`.
pub fn zeroArray(array: *[8]u8) void {
    _ = array;
    @panic("TODO");
}

/// Returns a slice of all four elements that shares memory with `array`.
pub fn asSlice(array: *[4]i32) []i32 {
    _ = array;
    @panic("TODO");
}

/// Returns a pointer to the first three elements of `items`.
pub fn firstThree(items: []const u8) *const [3]u8 {
    _ = items;
    @panic("TODO");
}

/// Returns the many-item pointer to the first element of `items`.
pub fn dataPointer(items: []const u16) [*]const u16 {
    _ = items;
    @panic("TODO");
}

/// Returns a copy of the array that does not share memory with `array`.
pub fn copyArray(array: *const [4]i32) [4]i32 {
    _ = array;
    @panic("TODO");
}
