/// Character statistics.
pub const Stats = struct {
    name: []const u8 = "",
    level: u16 = 1,
    strength: u8 = 0,
    agility: u8 = 0,
    intellect: u8 = 0,
};

/// Returns the integer field called `name`.
pub fn get(stats: Stats, comptime name: []const u8) u16 {
    _ = stats;
    _ = name;
    @panic("TODO");
}

/// Stores `value` in the integer field called `name`. Callers guarantee `value` fits in the field type.
pub fn set(stats: *Stats, comptime name: []const u8, value: u16) void {
    _ = stats;
    _ = name;
    _ = value;
    @panic("TODO");
}

/// Adds `amount` to the integer field called `name`, clamped to the largest value of the field type.
pub fn boost(stats: *Stats, comptime name: []const u8, amount: u8) void {
    _ = stats;
    _ = name;
    _ = amount;
    @panic("TODO");
}

/// Returns the sum of every integer field of the struct `value`; fields of other types are ignored.
pub fn sumIntFields(value: anytype) i64 {
    _ = value;
    @panic("TODO");
}

/// Returns the name of the `u8` field of `stats` with the largest value; ties go to the field declared first.
pub fn highestStat(stats: Stats) []const u8 {
    _ = stats;
    @panic("TODO");
}
