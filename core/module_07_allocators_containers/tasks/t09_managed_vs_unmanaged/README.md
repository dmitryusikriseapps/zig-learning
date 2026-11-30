# T09: Managed vs Unmanaged

## Description

Implement the same stock ledger on a managed hash map that stores its allocator and on an unmanaged one that receives it per call, and move data between them.

## Requirements

- `ManagedStock` has the field `quantities: std.AutoHashMap(u32, u32)`; `UnmanagedStock` has the field `quantities: std.AutoHashMapUnmanaged(u32, u32) = .empty`. Both map an item id to a positive quantity.
- `ManagedStock.init(gpa: Allocator) ManagedStock` returns an empty stock that allocates with `gpa`; `ManagedStock.deinit(self: *ManagedStock) void` frees it.
- `UnmanagedStock.deinit(self: *UnmanagedStock, gpa: Allocator) void` frees it.
- `add` (`ManagedStock.add(self, item: u32, amount: u32)`, `UnmanagedStock.add(self, gpa: Allocator, item: u32, amount: u32)`) increases the quantity of `item` by `amount`; adding `0` changes nothing. It returns `error.OutOfMemory` when an allocation fails and leaves the stock unchanged.
- `take(self, item: u32, amount: u32) error{OutOfStock}!void` decreases the quantity of `item` by `amount`, removes `item` when its quantity reaches `0`, and returns `error.OutOfStock` without changes when the quantity is smaller than `amount`.
- `quantity(self, item: u32) u32` returns the quantity of `item`, or `0` when it is not stocked.
- `distinctItems(self) usize` returns the number of stocked items.
- `toUnmanaged(stock: *ManagedStock) UnmanagedStock` moves every item of `stock` into the result without allocating; the result is freed with the allocator of `stock`, and `stock` is left empty and usable.
- `toManaged(stock: *UnmanagedStock, gpa: Allocator) ManagedStock` moves every item of `stock` into a result that allocates with `gpa` without allocating; `stock` is left empty and usable.

## Docs

- [std.AutoHashMap](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMap)
- [std.AutoHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMapUnmanaged)
- [std.HashMap](https://ziglang.org/documentation/0.17.1/std/#std.HashMap)
- [std.HashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.HashMapUnmanaged)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)

## Done When

- `zig build test -Dmodule=07 -Dtask=09` passes.
