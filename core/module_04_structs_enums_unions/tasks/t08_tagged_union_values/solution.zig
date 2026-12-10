const math = @import("std").math;

/// A dynamically typed value.
pub const Value = union(enum) {
    none: void,
    boolean: bool,
    integer: i64,
    number: f64,

    /// Returns whether the value counts as true.
    pub fn isTruthy(self: Value) bool {
        return switch (self) {
            .none => false,
            .boolean => |v| v,
            .integer => |v| v != 0,
            .number => |v| !math.isNan(v) and v != 0.0,
        };
    }

    /// Flips a boolean, negates an integer with wrapping and negates a number in place.
    pub fn negate(self: *Value) void {
        switch (self.*) {
            .boolean => |*v| v.* = !v.*,
            .integer => |*v| v.* = -%v.*,
            .number => |*v| v.* = -v.*,
            .none => {},
        }
    }

    /// Adds `1` to an integer or a number in place.
    pub fn increment(self: *Value) error{ NotNumeric, Overflow }!void {
        switch (self.*) {
            .integer => |*v| {
                const sum, const overflow = @addWithOverflow(v.*, 1);

                if (overflow != 0) {
                    return error.Overflow;
                }

                v.* = sum;
            },
            .number => |*v| v.* += 1,
            .none, .boolean => return error.NotNumeric,
        }
    }

    /// Turns a boolean into an integer and an integer into a number in place.
    pub fn promote(self: *Value) void {
        switch (self.*) {
            .boolean => |v| self.* = .{ .integer = @intFromBool(v) },
            .integer => |v| self.* = .{ .number = @floatFromInt(v) },
            .number, .none => {},
        }
    }

    /// Returns whether both values have the same active tag and equal payloads.
    pub fn eql(self: Value, other: Value) bool {
        return switch (self) {
            .none => other == .none,
            .boolean => |v| other == .boolean and v == other.boolean,
            .integer => |v| other == .integer and v == other.integer,
            .number => |v| other == .number and v == other.number,
        };
    }
};

/// Returns the sum of all integers and numbers in `values`.
pub fn sumNumeric(values: []const Value) f64 {
    var sum: f64 = 0.0;

    for (values) |value| {
        switch (value) {
            .integer => |v| sum += @floatFromInt(v),
            .number => |v| sum += v,
            .none, .boolean => {},
        }
    }

    return sum;
}
