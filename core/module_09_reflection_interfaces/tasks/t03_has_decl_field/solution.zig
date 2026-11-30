/// Returns whether the struct, union or enum `T` has a field called `name`.
pub fn hasFieldNamed(comptime T: type, comptime name: []const u8) bool {
    _ = T;
    _ = name;
    @panic("TODO");
}

/// Returns `T.version` when `T` has a public `version` declaration, otherwise `0`.
pub fn versionOf(comptime T: type) u32 {
    _ = T;
    @panic("TODO");
}

/// Returns `value.describe()` when the type of `value` has a public `describe` declaration, otherwise `"unknown"`.
pub fn describe(value: anytype) []const u8 {
    _ = value;
    @panic("TODO");
}

/// Returns the `id` field of `value`, otherwise `value.getId()`, otherwise `null`.
pub fn idOf(value: anytype) ?u64 {
    _ = value;
    @panic("TODO");
}

/// Copies every field of `src` into the same-named, same-typed field of `dst.*` and returns the number of copied fields.
pub fn copyCommonFields(dst: anytype, src: anytype) usize {
    _ = dst;
    _ = src;
    @panic("TODO");
}
