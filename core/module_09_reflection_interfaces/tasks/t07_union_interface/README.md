# T07: Union Interface

## Description

Model interchangeable discount rules as structs with the same methods and dispatch to them through a tagged union.

## Requirements

- `Flat` has fields `amount: u32` and `uses: u32 = 0`; `apply(self: Flat, price: u32) u32` returns `price - amount`, clamped to `0`; `label(self: Flat) []const u8` returns `"flat"`.
- `Percent` has fields `percent: u7` (at most `100`) and `uses: u32 = 0`; `apply(self: Percent, price: u32) u32` returns `price` minus `price * percent / 100` rounded down, without overflow for any `price`; `label(self: Percent) []const u8` returns `"percent"`.
- `Threshold` has fields `minimum: u32`, `amount: u32` and `uses: u32 = 0`; `apply(self: Threshold, price: u32) u32` returns `price - amount`, clamped to `0`, when `price >= minimum`, otherwise `price`; `label(self: Threshold) []const u8` returns `"threshold"`.
- `pub const Discount = union(enum) { flat: Flat, percent: Percent, threshold: Threshold };`
- `Discount.apply(self: Discount, price: u32) u32` and `Discount.label(self: Discount) []const u8` call the method of the active variant.
- `Discount.redeem(self: *Discount, price: u32) u32` increments `uses` of the active variant and returns `apply(price)`.
- `Discount.useCount(self: Discount) u32` returns `uses` of the active variant.
- Every `Discount` method uses a single `inline else` prong instead of one prong per variant.
- `applyAll(discounts: []const Discount, price: u32) u32` applies every discount in order, each to the result of the previous one.
- `best(discounts: []const Discount, price: u32) ?Discount` returns the discount giving the lowest price, the first one on ties, or `null` when `discounts` is empty.
- `countOf(discounts: []const Discount, tag: std.meta.Tag(Discount)) usize` returns the number of discounts with the active variant `tag`.

## Docs

- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [Inline Switch Prongs](https://ziglang.org/documentation/0.17.1/#Inline-Switch-Prongs)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [std.meta.Tag](https://ziglang.org/documentation/0.17.1/std/#std.meta.Tag)
- [std.meta.activeTag](https://ziglang.org/documentation/0.17.1/std/#std.meta.activeTag)

## Done When

- `zig build test -Dmodule=09 -Dtask=07` passes.
