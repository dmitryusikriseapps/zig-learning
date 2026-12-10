const std = @import("std");
const Allocator = std.mem.Allocator;

/// Fixed-capacity least-recently-used cache from string keys to `u32` values.
pub const LruCache = struct {
    /// Returns an empty cache that holds at most `capacity` entries.
    pub fn init(capacity: usize) LruCache {
        _ = capacity;
        @panic("TODO");
    }

    /// Frees every entry, key and container.
    pub fn deinit(self: *LruCache, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Stores `value` under a copy of `key` as the most recently used entry, evicting the least
    /// recently used entry when full. Leaves the cache unchanged on failure.
    pub fn put(self: *LruCache, gpa: Allocator, key: []const u8, value: u32) Allocator.Error!void {
        _ = self;
        _ = gpa;
        _ = key;
        _ = value;
        @panic("TODO");
    }

    /// Returns the value of `key` and marks it most recently used, or returns `null`.
    pub fn get(self: *LruCache, key: []const u8) ?u32 {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Returns the value of `key` without changing the recency order, or returns `null`.
    pub fn peek(self: *const LruCache, key: []const u8) ?u32 {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Removes and frees the entry of `key` and returns whether it existed.
    pub fn remove(self: *LruCache, gpa: Allocator, key: []const u8) bool {
        _ = self;
        _ = gpa;
        _ = key;
        @panic("TODO");
    }

    /// Returns the number of entries.
    pub fn count(self: *const LruCache) usize {
        _ = self;
        @panic("TODO");
    }

    /// Returns a caller-owned slice of the cache-owned keys from most to least recently used.
    pub fn keysByRecency(self: *const LruCache, gpa: Allocator) Allocator.Error![][]const u8 {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }
};
