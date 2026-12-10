const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns the first item of `items` that equals an earlier item, or `null` when all items are distinct.
pub fn firstRepeat(gpa: Allocator, items: []const u32) Allocator.Error!?u32 {
    _ = gpa;
    _ = items;
    @panic("TODO");
}

/// Returns the distinct items of `items` in order of first occurrence. The caller owns the slice.
pub fn dedupe(gpa: Allocator, items: []const u32) Allocator.Error![]u32 {
    _ = gpa;
    _ = items;
    @panic("TODO");
}

/// Returns the number of bytes `std.MultiArrayList(T)` needs to store `n` elements of the struct `T`.
pub fn soaBytes(comptime T: type, n: usize) usize {
    _ = T;
    _ = n;
    @panic("TODO");
}

/// Returns a map from keys of type `K` to lists of values of type `V`, with keys in order of first `add`.
/// `.{}` is empty. With a zero-bit `V` it is an ordered set of keys with a counter per key.
pub fn Groups(comptime K: type, comptime V: type) type {
    return struct {
        const Self = @This();

        map: std.array_hash_map.Auto(K, std.ArrayList(V)) = .empty,

        /// Frees all memory.
        pub fn deinit(self: *Self, gpa: Allocator) void {
            _ = self;
            _ = gpa;
            @panic("TODO");
        }

        /// Appends `value` to the group of `key`, creating the group after all others when it is new.
        pub fn add(self: *Self, gpa: Allocator, key: K, value: V) Allocator.Error!void {
            _ = self;
            _ = gpa;
            _ = key;
            _ = value;
            @panic("TODO");
        }

        /// Returns the number of values added under `key`.
        pub fn count(self: *const Self, key: K) usize {
            _ = self;
            _ = key;
            @panic("TODO");
        }

        /// Returns the values added under `key` in order, or an empty slice.
        pub fn values(self: *const Self, key: K) []const V {
            _ = self;
            _ = key;
            @panic("TODO");
        }

        /// Returns the keys in order of first `add`.
        pub fn keys(self: *const Self) []const K {
            _ = self;
            @panic("TODO");
        }

        /// Returns the number of values in all groups.
        pub fn total(self: *const Self) usize {
            _ = self;
            @panic("TODO");
        }

        /// Removes the group of `key` and returns whether it existed. The other keys keep their order.
        pub fn remove(self: *Self, gpa: Allocator, key: K) bool {
            _ = self;
            _ = gpa;
            _ = key;
            @panic("TODO");
        }
    };
}
