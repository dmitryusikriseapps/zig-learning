/// Returns a stack of at most `capacity` items of type `T`. `.{}` is an empty stack.
pub fn Stack(comptime T: type, comptime capacity: usize) type {
    return struct {
        const Self = @This();

        pub const Error = error{StackFull};

        items: [capacity]T = undefined,
        len: usize = 0,

        /// Adds `item` on top. Returns `error.StackFull` when the stack holds `capacity` items.
        pub fn push(self: *Self, item: T) Error!void {
            _ = self;
            _ = item;
            @panic("TODO");
        }

        /// Removes and returns the top item, or `null` when empty.
        pub fn pop(self: *Self) ?T {
            _ = self;
            @panic("TODO");
        }

        /// Returns the top item without removing it, or `null` when empty.
        pub fn peek(self: *const Self) ?T {
            _ = self;
            @panic("TODO");
        }

        /// Returns whether the stack holds no items.
        pub fn isEmpty(self: *const Self) bool {
            _ = self;
            @panic("TODO");
        }

        /// Returns whether the stack holds `capacity` items.
        pub fn isFull(self: *const Self) bool {
            _ = self;
            @panic("TODO");
        }

        /// Returns the items from bottom to top.
        pub fn slice(self: *const Self) []const T {
            _ = self;
            @panic("TODO");
        }

        /// Removes every item.
        pub fn clear(self: *Self) void {
            _ = self;
            @panic("TODO");
        }
    };
}
