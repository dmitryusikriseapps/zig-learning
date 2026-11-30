/// A dynamically typed value.
pub const Value = union(enum) {
    none: void,
    boolean: bool,
    integer: i64,
    number: f64,

    /// Returns whether the value counts as true.
    pub fn isTruthy(self: Value) bool {
        _ = self;
        @panic("TODO");
    }

    /// Flips a boolean, negates an integer with wrapping and negates a number in place.
    pub fn negate(self: *Value) void {
        _ = self;
        @panic("TODO");
    }

    /// Adds `1` to an integer or a number in place.
    pub fn increment(self: *Value) error{ NotNumeric, Overflow }!void {
        _ = self;
        @panic("TODO");
    }

    /// Turns a boolean into an integer and an integer into a number in place.
    pub fn promote(self: *Value) void {
        _ = self;
        @panic("TODO");
    }

    /// Returns whether both values have the same active tag and equal payloads.
    pub fn eql(self: Value, other: Value) bool {
        _ = self;
        _ = other;
        @panic("TODO");
    }
};

/// Returns the sum of all integers and numbers in `values`.
pub fn sumNumeric(values: []const Value) f64 {
    _ = values;
    @panic("TODO");
}
