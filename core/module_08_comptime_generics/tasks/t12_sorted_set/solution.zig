/// Returns a set of at most `capacity` distinct items of type `T`, kept in `lessThan` order.
/// `.{}` is an empty set. `capacity` must not be `0`.
pub fn SortedSet(comptime T: type, comptime capacity: usize, comptime lessThan: fn (a: T, b: T) bool) type {
    _ = lessThan;
    return struct {
        const Self = @This();

        pub const Error = error{SetFull};

        buffer: [capacity]T = undefined,
        len: usize = 0,

        /// Adds `value` and returns `true`; returns `false` when an equal value is present.
        /// Returns `error.SetFull` when the set is full and `value` is new.
        pub fn insert(self: *Self, value: T) Error!bool {
            _ = self;
            _ = value;
            @panic("TODO");
        }

        /// Inserts every element of the tuple or array `values` in order and returns how many were new.
        pub fn insertAll(self: *Self, values: anytype) Error!usize {
            _ = self;
            _ = values;
            @panic("TODO");
        }

        /// Returns whether an equal value is present.
        pub fn contains(self: *const Self, value: T) bool {
            _ = self;
            _ = value;
            @panic("TODO");
        }

        /// Removes an equal value and returns whether one was present.
        pub fn remove(self: *Self, value: T) bool {
            _ = self;
            _ = value;
            @panic("TODO");
        }

        /// Returns the first item, or `null` when empty.
        pub fn min(self: *const Self) ?T {
            _ = self;
            @panic("TODO");
        }

        /// Returns the last item, or `null` when empty.
        pub fn max(self: *const Self) ?T {
            _ = self;
            @panic("TODO");
        }

        /// Returns the items in order.
        pub fn items(self: *const Self) []const T {
            _ = self;
            @panic("TODO");
        }
    };
}
