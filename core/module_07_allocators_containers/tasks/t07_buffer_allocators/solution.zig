const std = @import("std");
const Allocator = std.mem.Allocator;

/// Splits `text` on every `delimiter` and returns the parts in a slice allocated from `buffer`.
pub fn splitIntoBuffer(buffer: []u8, text: []const u8, delimiter: u8) Allocator.Error![]const []const u8 {
    _ = buffer;
    _ = text;
    _ = delimiter;
    @panic("TODO");
}

/// Returns how many `item_len`-byte allocations a fixed buffer allocator over `buffer` serves.
pub fn countAllocations(buffer: []u8, item_len: usize) usize {
    _ = buffer;
    _ = item_len;
    @panic("TODO");
}

/// Returns the number of distinct values, allocating from `scratch` first and `fallback` second.
pub fn countDistinct(scratch: []u8, fallback: Allocator, values: []const u32) Allocator.Error!usize {
    _ = scratch;
    _ = fallback;
    _ = values;
    @panic("TODO");
}
