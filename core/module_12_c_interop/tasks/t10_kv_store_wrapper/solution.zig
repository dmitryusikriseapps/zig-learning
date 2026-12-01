const std = @import("std");
const Allocator = std.mem.Allocator;

/// Errors of `Store.put`.
pub const PutError = error{ OutOfMemory, InvalidKey, InvalidValue, Full };

/// Zig wrapper of a C key-value store.
pub const Store = struct {
    /// Returns a store for at most `max_entries` entries.
    pub fn open(max_entries: usize) error{ InvalidCapacity, OutOfMemory }!Store {
        _ = max_entries;
        @panic("TODO");
    }

    /// Frees the C store.
    pub fn close(self: *Store) void {
        _ = self;
        @panic("TODO");
    }

    /// Stores `value` under `key`, using `gpa` for temporary zero-terminated copies.
    pub fn put(self: *Store, gpa: Allocator, key: []const u8, value: []const u8) PutError!void {
        _ = self;
        _ = gpa;
        _ = key;
        _ = value;
        @panic("TODO");
    }

    /// Returns the value of `key`, owned by the store and valid until it next changes, or `null`.
    pub fn get(self: *const Store, key: [:0]const u8) ?[]const u8 {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Removes `key` and returns whether it existed.
    pub fn remove(self: *Store, key: [:0]const u8) bool {
        _ = self;
        _ = key;
        @panic("TODO");
    }

    /// Returns the number of entries.
    pub fn count(self: *const Store) usize {
        _ = self;
        @panic("TODO");
    }

    /// Returns caller-owned copies of the keys in insertion order; free them with `freeKeys`.
    pub fn keys(self: *const Store, gpa: Allocator) Allocator.Error![][]u8 {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Returns the first key whose value equals `value`, owned by the store, or `null`.
    pub fn findKey(self: *const Store, value: []const u8) ?[]const u8 {
        _ = self;
        _ = value;
        @panic("TODO");
    }

    /// Returns a caller-owned copy of the `key=value` lines that C serializes.
    pub fn serialize(self: *const Store, gpa: Allocator) Allocator.Error![]u8 {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }
};

/// Frees a result of `Store.keys`.
pub fn freeKeys(gpa: Allocator, keys: [][]u8) void {
    _ = gpa;
    _ = keys;
    @panic("TODO");
}
