const std = @import("std");
const Allocator = std.mem.Allocator;

/// Registry-owned copies of names in insertion order.
pub const Registry = struct {
    names: std.ArrayList([]u8) = .empty,

    /// Frees every name and the list.
    pub fn deinit(self: *Registry, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Appends a copy of `name`. Leaves the registry unchanged on failure.
    pub fn add(self: *Registry, gpa: Allocator, name: []const u8) Allocator.Error!void {
        _ = self;
        _ = gpa;
        _ = name;
        @panic("TODO");
    }

    /// Appends copies of all `names`, or none of them.
    pub fn addAll(self: *Registry, gpa: Allocator, names: []const []const u8) Allocator.Error!void {
        _ = self;
        _ = gpa;
        _ = names;
        @panic("TODO");
    }

    /// Removes and frees the first name equal to `name` and returns whether one was removed.
    pub fn remove(self: *Registry, gpa: Allocator, name: []const u8) bool {
        _ = self;
        _ = gpa;
        _ = name;
        @panic("TODO");
    }

    /// Returns whether `name` is registered.
    pub fn contains(self: *const Registry, name: []const u8) bool {
        _ = self;
        _ = name;
        @panic("TODO");
    }

    /// Returns the number of names.
    pub fn count(self: *const Registry) usize {
        _ = self;
        @panic("TODO");
    }
};

/// Returns the number of leaks a `SafeAllocator` over `backing` reports after `allocations`
/// 16-byte allocations of which the first `frees` are freed.
pub fn leakCount(backing: Allocator, allocations: usize, frees: usize) Allocator.Error!usize {
    _ = backing;
    _ = allocations;
    _ = frees;
    @panic("TODO");
}
