/// Returns a closed interval type over `T` with `lo <= hi`.
pub fn Interval(comptime T: type) type {
    return struct {
        lo: T,
        hi: T,

        const Self = @This();

        /// Returns the interval between `a` and `b` in either order.
        pub fn init(a: T, b: T) Self {
            _ = a;
            _ = b;
            @panic("TODO");
        }

        /// Returns `hi - lo`.
        pub fn width(self: Self) T {
            _ = self;
            @panic("TODO");
        }

        /// Returns whether `lo <= x <= hi`.
        pub fn contains(self: Self, x: T) bool {
            _ = self;
            _ = x;
            @panic("TODO");
        }

        /// Returns the overlap of both intervals, or `null` when they do not overlap.
        pub fn intersect(self: Self, other: Self) ?Self {
            _ = self;
            _ = other;
            @panic("TODO");
        }

        /// Returns the smallest interval containing both intervals.
        pub fn hull(self: Self, other: Self) Self {
            _ = self;
            _ = other;
            @panic("TODO");
        }
    };
}

/// Returns a singly linked chain link type holding a `T`.
pub fn Chain(comptime T: type) type {
    return struct {
        value: T,
        next: ?*const Self = null,

        const Self = @This();

        /// Returns the number of links from `self` to the end of the chain.
        pub fn len(self: *const Self) usize {
            _ = self;
            @panic("TODO");
        }

        /// Returns the value of the final link.
        pub fn last(self: *const Self) T {
            _ = self;
            @panic("TODO");
        }

        /// Returns the first link from `self` holding `value`, or `null`.
        pub fn find(self: *const Self, value: T) ?*const Self {
            _ = self;
            _ = value;
            @panic("TODO");
        }
    };
}
