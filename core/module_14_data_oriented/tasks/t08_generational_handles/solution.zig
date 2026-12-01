const std = @import("std");

/// Identifies a value in a `Pool`: the slot index and the generation of the slot when the value was inserted.
pub const Handle = packed struct(u16) {
    index: u10,
    generation: u6,
};

/// The number of slots a `Pool` can hold.
pub const max_slots = 1 << @bitSizeOf(u10);

/// Returns a pool of `T` values addressed by generational handles. `.{}` is an empty pool.
pub fn Pool(comptime T: type) type {
    return struct {
        const Self = @This();

        pub const Error = std.mem.Allocator.Error || error{PoolFull};

        /// One storage slot.
        pub const Slot = struct {
            value: T,
            generation: u6,
            alive: bool,
        };

        slots: std.MultiArrayList(Slot) = .empty,
        free: std.ArrayList(u10) = .empty,
        live: usize = 0,

        /// Frees all memory of the pool.
        pub fn deinit(self: *Self, gpa: std.mem.Allocator) void {
            _ = self;
            _ = gpa;
            @panic("TODO");
        }

        /// Stores `value` and returns its handle.
        pub fn insert(self: *Self, gpa: std.mem.Allocator, value: T) Error!Handle {
            _ = self;
            _ = gpa;
            _ = value;
            @panic("TODO");
        }

        /// Returns a pointer to the value of `handle`, or `null` when the handle is stale.
        pub fn get(self: *const Self, handle: Handle) ?*T {
            _ = self;
            _ = handle;
            @panic("TODO");
        }

        /// Returns whether `handle` refers to a stored value.
        pub fn contains(self: *const Self, handle: Handle) bool {
            _ = self;
            _ = handle;
            @panic("TODO");
        }

        /// Removes the value of `handle` and returns it, or returns `null` when the handle is stale.
        pub fn remove(self: *Self, handle: Handle) ?T {
            _ = self;
            _ = handle;
            @panic("TODO");
        }

        /// Returns the number of stored values.
        pub fn count(self: *const Self) usize {
            _ = self;
            @panic("TODO");
        }

        /// Writes the handles of all stored values in slot order into `out` and returns the filled part.
        pub fn handles(self: *const Self, out: []Handle) []Handle {
            _ = self;
            _ = out;
            @panic("TODO");
        }
    };
}
