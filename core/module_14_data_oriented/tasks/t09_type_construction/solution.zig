const std = @import("std");

/// Returns the lowest `bits` bits of `raw` read as a signed two's complement integer.
pub fn signExtend(comptime bits: u16, raw: u64) i64 {
    _ = bits;
    _ = raw;
    @panic("TODO");
}

/// Returns whether `value` can be stored in an integer with `signedness` and `bits`.
pub fn fitsIn(comptime signedness: std.lang.Signedness, comptime bits: u16, value: i128) bool {
    _ = signedness;
    _ = bits;
    _ = value;
    @panic("TODO");
}

/// Returns `@sizeOf` a packed struct with one unsigned field of each width in `widths`.
pub fn packedSize(comptime widths: []const u16) usize {
    _ = widths;
    @panic("TODO");
}

/// Packs `values` into consecutive bit fields of `widths`, the first field in the lowest bits.
pub fn pack(comptime widths: []const u16, values: [widths.len]u64) error{ValueTooWide}!u64 {
    _ = values;
    @panic("TODO");
}

/// Splits the low bits of `word` into consecutive bit fields of `widths`, the first field in the lowest bits.
pub fn unpack(comptime widths: []const u16, word: u64) [widths.len]u64 {
    _ = word;
    @panic("TODO");
}

/// Returns the value of the tag called `name` in an enum with the tags `names` and the values `values`.
pub fn tagValue(comptime names: []const []const u8, comptime values: []const u16, name: []const u8) ?u16 {
    _ = names;
    _ = values;
    _ = name;
    @panic("TODO");
}

/// Returns the bytes of `value` read as a `U`, through an extern union of `T` and `U`.
pub fn reinterpret(comptime T: type, comptime U: type, value: T) U {
    _ = value;
    @panic("TODO");
}

/// Returns `items[0..index]` and `items[index..]`, with `index` limited to `items.len`.
pub fn splitAt(comptime T: type, items: []const T, index: usize) @Tuple(&.{ []const T, []const T }) {
    _ = items;
    _ = index;
    @panic("TODO");
}
