/// Matches `enum ValueKind` in `c/values.c`.
pub const Kind = enum(c_int) {
    int = 1,
    float = 2,
    bytes = 4,
    _,
};

/// Matches `union ValuePayload` in `c/values.c`.
pub const Payload = extern union {
    int: i64,
    float: f64,
    bytes: [8]u8,
};

/// Matches `struct Value` in `c/values.c`.
pub const CValue = extern struct {
    kind: Kind,
    payload: Payload,
};

/// Zig representation of a C value.
pub const Value = union(enum) {
    int: i64,
    float: f64,
    bytes: [8]u8,
};

/// Returns the C value of `value`, built by the C constructors.
pub fn toC(value: Value) CValue {
    _ = value;
    @panic("TODO");
}

/// Returns the Zig value of a C value, or `error.UnknownKind`.
pub fn fromC(value: CValue) error{UnknownKind}!Value {
    _ = value;
    @panic("TODO");
}

/// Returns the description C writes for `value` into `buf`.
pub fn describe(value: Value, buf: []u8) error{NoSpaceLeft}![]const u8 {
    _ = value;
    _ = buf;
    @panic("TODO");
}

/// Returns the payload bytes of the C value of `value` as a native-endian integer, read by C.
pub fn rawBits(value: Value) u64 {
    _ = value;
    @panic("TODO");
}
