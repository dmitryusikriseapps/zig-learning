const std = @import("std");
const Allocator = std.mem.Allocator;

/// Stock ledger on a hash map that stores its allocator.
pub const ManagedStock = struct {
    quantities: std.AutoHashMap(u32, u32),

    /// Returns an empty stock that allocates with `gpa`.
    pub fn init(gpa: Allocator) ManagedStock {
        _ = gpa;
        @panic("TODO");
    }

    /// Frees the stock.
    pub fn deinit(self: *ManagedStock) void {
        _ = self;
        @panic("TODO");
    }

    /// Increases the quantity of `item` by `amount`. Leaves the stock unchanged on failure.
    pub fn add(self: *ManagedStock, item: u32, amount: u32) Allocator.Error!void {
        _ = self;
        _ = item;
        _ = amount;
        @panic("TODO");
    }

    /// Decreases the quantity of `item` by `amount`, removing `item` when it reaches `0`.
    pub fn take(self: *ManagedStock, item: u32, amount: u32) error{OutOfStock}!void {
        _ = self;
        _ = item;
        _ = amount;
        @panic("TODO");
    }

    /// Returns the quantity of `item`, or `0` when it is not stocked.
    pub fn quantity(self: *const ManagedStock, item: u32) u32 {
        _ = self;
        _ = item;
        @panic("TODO");
    }

    /// Returns the number of stocked items.
    pub fn distinctItems(self: *const ManagedStock) usize {
        _ = self;
        @panic("TODO");
    }
};

/// Stock ledger on a hash map that receives its allocator per call.
pub const UnmanagedStock = struct {
    quantities: std.AutoHashMapUnmanaged(u32, u32) = .empty,

    /// Frees the stock.
    pub fn deinit(self: *UnmanagedStock, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Increases the quantity of `item` by `amount`. Leaves the stock unchanged on failure.
    pub fn add(self: *UnmanagedStock, gpa: Allocator, item: u32, amount: u32) Allocator.Error!void {
        _ = self;
        _ = gpa;
        _ = item;
        _ = amount;
        @panic("TODO");
    }

    /// Decreases the quantity of `item` by `amount`, removing `item` when it reaches `0`.
    pub fn take(self: *UnmanagedStock, item: u32, amount: u32) error{OutOfStock}!void {
        _ = self;
        _ = item;
        _ = amount;
        @panic("TODO");
    }

    /// Returns the quantity of `item`, or `0` when it is not stocked.
    pub fn quantity(self: *const UnmanagedStock, item: u32) u32 {
        _ = self;
        _ = item;
        @panic("TODO");
    }

    /// Returns the number of stocked items.
    pub fn distinctItems(self: *const UnmanagedStock) usize {
        _ = self;
        @panic("TODO");
    }
};

/// Moves every item of `stock` into the result without allocating; `stock` is left empty.
pub fn toUnmanaged(stock: *ManagedStock) UnmanagedStock {
    _ = stock;
    @panic("TODO");
}

/// Moves every item of `stock` into a result that allocates with `gpa`; `stock` is left empty.
pub fn toManaged(stock: *UnmanagedStock, gpa: Allocator) ManagedStock {
    _ = stock;
    _ = gpa;
    @panic("TODO");
}
