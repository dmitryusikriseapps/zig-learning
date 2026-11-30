/// Returns a struct holding two values of type `T`.
pub fn Pair(comptime T: type) type {
    return struct {
        const Self = @This();

        first: T,
        second: T,

        /// Returns a pair with `first` and `second` exchanged.
        pub fn swapped(self: Self) Self {
            _ = self;
            @panic("TODO");
        }

        /// Returns the larger of the two fields.
        pub fn larger(self: Self) T {
            _ = self;
            @panic("TODO");
        }

        /// Returns whether both fields are equal.
        pub fn eql(self: Self, other: Self) bool {
            _ = self;
            _ = other;
            @panic("TODO");
        }
    };
}

/// Returns a struct describing the half-open range `[start, end)` of type `T`.
pub fn Range(comptime T: type) type {
    return struct {
        const Self = @This();

        start: T,
        end: T,

        /// Returns `end - start`.
        pub fn len(self: Self) T {
            _ = self;
            @panic("TODO");
        }

        /// Returns whether `start <= value < end`.
        pub fn contains(self: Self, value: T) bool {
            _ = self;
            _ = value;
            @panic("TODO");
        }

        /// Returns whether the ranges share at least one value.
        pub fn overlaps(self: Self, other: Self) bool {
            _ = self;
            _ = other;
            @panic("TODO");
        }

        /// Returns the shared range, or `null` when the ranges do not overlap.
        pub fn intersection(self: Self, other: Self) ?Self {
            _ = self;
            _ = other;
            @panic("TODO");
        }
    };
}
