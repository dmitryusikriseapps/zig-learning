/// Returns the number of named tags of the enum `E`.
pub fn tagCount(comptime E: type) usize {
    _ = E;
    @panic("TODO");
}

/// Returns the tag name of the enum value `value`.
pub fn nameOf(value: anytype) []const u8 {
    _ = value;
    @panic("TODO");
}

/// Returns the tag of `E` called exactly `name`, or `null`.
pub fn parse(comptime E: type, name: []const u8) ?E {
    _ = name;
    @panic("TODO");
}

/// Returns the tag declared after `value`; the last tag is followed by the first.
pub fn next(value: anytype) @TypeOf(value) {
    @panic("TODO");
}

/// Returns the largest backing integer among the named tags of `E`.
pub fn maxBacking(comptime E: type) i64 {
    _ = E;
    @panic("TODO");
}

/// Returns the tag name of `value`, or `null` when `value` is an unnamed value of a non-exhaustive enum.
pub fn nameOrNull(value: anytype) ?[]const u8 {
    _ = value;
    @panic("TODO");
}

/// Returns the value of `E` whose backing integer is `value`, or `null` when no such value exists.
pub fn fromBacking(comptime E: type, value: i64) ?E {
    _ = value;
    @panic("TODO");
}
