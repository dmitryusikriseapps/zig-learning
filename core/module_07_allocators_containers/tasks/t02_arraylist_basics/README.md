# T02: ArrayList Basics

## Description

Grow, shrink and hand off `std.ArrayList` values that receive their allocator on every call.

## Requirements

- `evens(gpa: Allocator, values: []const i32) Allocator.Error![]i32` returns a caller-owned slice of the even numbers of `values`, in order.
- `appendDigits(gpa: Allocator, list: *std.ArrayList(u8), number: u32) Allocator.Error!void` appends the decimal ASCII digits of `number` to `list`, most significant first, without leading zeros; `0` appends `"0"`.
- `removeAll(list: *std.ArrayList(i32), value: i32) usize` removes every item equal to `value` from `list`, keeps the order of the other items and returns the number of removed items. It never allocates.
- `popSum(list: *std.ArrayList(i32), count: usize) i64` removes up to `count` items from the end of `list` and returns their sum; it stops early when `list` becomes empty.
- `evens` and `appendDigits` return `error.OutOfMemory` when an allocation fails, leak nothing, and `appendDigits` leaves `list` unchanged in that case.

## Docs

- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.array_list.Aligned](https://ziglang.org/documentation/0.17.1/std/#std.array_list.Aligned)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=07 -Dtask=02` passes.
