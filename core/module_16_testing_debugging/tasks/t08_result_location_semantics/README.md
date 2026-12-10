# T08: Result Location Semantics

## Description

Use result types and decl literals, avoid the aliasing pitfall of result locations when a value is
rebuilt from itself, and replace faulty default field values with declarations.

## Requirements

- An expression's _result type_ is the type its context requires: the declared type in
  `const p: Point = ...`, a parameter type, a field type inside a struct literal, a return type.
  Decl literals such as `.origin` and `.init(3, 4)` look up a declaration in that type, and casts
  such as `@intFromFloat` take their destination type from it. `@as(T, x)` gives an expression a
  result type where the context has none, e.g. for an operand of `*` or `/`.
- An assignment like `p.* = .{ .x = p.y, .y = p.x }` writes every field of the literal directly into
  its _result location_ `p.*`, in order, so later fields read values that earlier fields have
  already overwritten. Each in-place function below must give the right result even though it
  rebuilds its target from the target itself.
- `Point.init(x: i32, y: i32) Point` returns `(x, y)`; `Point.origin` (given) is `(0, 0)`.
- `Point.swap(self: *Point) void` exchanges `x` and `y`.
- `Point.rotate(self: *Point) void` rotates by 90 degrees counterclockwise: `(x, y)` becomes
  `(-y, x)`.
- `Point.scale(self: Point, factor: f32) Point` multiplies both coordinates by `factor` and rounds
  each to the nearest integer, halfway cases away from zero (`@round`). Callers guarantee that the
  results fit in `i32`.
- `Mat2.mulInPlace(self: *Mat2, other: *const Mat2) void` replaces `self` with the matrix product
  `self * other` of `[[a, b], [c, d]]` matrices; `other` may point to `self`, so `m.mulInPlace(&m)`
  squares `m`.
- `reverse4(bytes: *[4]u8) void` reverses the order of the four bytes.
- `mean(values: []const u32) f64` returns the sum divided by the count, computed as `f64`, without
  overflowing the sum. Callers guarantee at least one value.
- `Range` is the half-open range `[start, end)` with fields `start: u32` and `end: u32`, in that
  order, and the invariant `start <= end`. The stub gives both fields a default value, so
  `.{ .start = 5 }` compiles and breaks the invariant: remove the default values and keep the ways
  to build a `Range` that preserve it, as declarations.
  - `Range.empty` is `[0, 0)`, used as `const r: Range = .empty;`.
  - `Range.init(a: u32, b: u32) Range` returns the range from the smaller to the larger of `a` and
    `b`.
  - `Range.len(self: Range) u32` returns `end - start`.

## Docs

- [Result Location Semantics](https://ziglang.org/documentation/0.17.1/#Result-Location-Semantics)
- [Result Types](https://ziglang.org/documentation/0.17.1/#Result-Types)
- [Result Locations](https://ziglang.org/documentation/0.17.1/#Result-Locations)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [Faulty Default Field Values](https://ziglang.org/documentation/0.17.1/#Faulty-Default-Field-Values)
- [Enum Literals](https://ziglang.org/documentation/0.17.1/#Enum-Literals)
- [@as](https://ziglang.org/documentation/0.17.1/#as)
- [@intFromFloat](https://ziglang.org/documentation/0.17.1/#intFromFloat)
- [@floatFromInt](https://ziglang.org/documentation/0.17.1/#floatFromInt)
- [@round](https://ziglang.org/documentation/0.17.1/#round)

## Done When

- `zig build test -Dmodule=16 -Dtask=08` passes.
