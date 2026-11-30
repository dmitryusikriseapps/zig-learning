/// Returns the first `n` elements of `items`, or all of `items` when `n > items.len`.
pub fn firstN(items: []const i32, n: usize) []const i32 {
    _ = items;
    _ = n;
    @panic("TODO");
}

/// Returns the last `n` elements of `items`, or all of `items` when `n > items.len`.
pub fn lastN(items: []const i32, n: usize) []const i32 {
    _ = items;
    _ = n;
    @panic("TODO");
}

/// Writes the sum of every window of `width` consecutive elements into `out` and returns the written part.
pub fn windowSums(items: []const i32, width: usize, out: []i32) []i32 {
    _ = items;
    _ = width;
    _ = out;
    @panic("TODO");
}

/// Returns the start index of the window of `width` consecutive elements with the largest sum.
pub fn maxWindowStart(items: []const i32, width: usize) usize {
    _ = items;
    _ = width;
    @panic("TODO");
}

/// Moves every element `amount` positions to the left in place, wrapping around.
pub fn rotateLeft(items: []i32, amount: usize) void {
    _ = items;
    _ = amount;
    @panic("TODO");
}
