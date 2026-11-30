/// Category of a type as reported by `@typeInfo`.
pub const Kind = enum { int, float, pointer, array, optional, @"struct", other };

/// Returns the `Kind` matching the `@typeInfo` tag of `T`, or `.other` for any other tag.
pub fn kindOf(comptime T: type) Kind {
    _ = T;
    @panic("TODO");
}

/// Returns the bit count of an integer or float type, or `0` for any other type.
pub fn bitsOf(comptime T: type) u16 {
    _ = T;
    @panic("TODO");
}

/// Returns `true` for signed integers and every float type, `false` otherwise.
pub fn isSigned(comptime T: type) bool {
    _ = T;
    @panic("TODO");
}

/// Returns the length of an array type, excluding any sentinel, or `0` for any other type.
pub fn arrayLen(comptime T: type) usize {
    _ = T;
    @panic("TODO");
}

/// Returns `@sizeOf` the child type of a pointer, array or optional type, or `0` for any other type.
pub fn childSize(comptime T: type) usize {
    _ = T;
    @panic("TODO");
}

/// Returns whether `T` is a pointer or slice type to `const` data.
pub fn isConstPointer(comptime T: type) bool {
    _ = T;
    @panic("TODO");
}

/// Returns the number of fields of a struct type, or `0` for any other type.
pub fn fieldCount(comptime T: type) usize {
    _ = T;
    @panic("TODO");
}
