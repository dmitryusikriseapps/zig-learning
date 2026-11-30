# T01: Point Struct

## Description

Model a 2D integer point as a struct with default field values and methods.

## Requirements

- `Point` is a struct with fields `x: i32 = 0` and `y: i32 = 0`.
- `Point.init(x: i32, y: i32) Point` returns the point `(x, y)`.
- `add(self: Point, other: Point) Point` returns the component-wise sum. Callers guarantee no overflow.
- `scale(self: Point, factor: i32) Point` returns both components multiplied by `factor`. Callers guarantee no overflow.
- `eql(self: Point, other: Point) bool` returns whether both components are equal.
- `manhattanDistance(self: Point, other: Point) u64` returns `|x1 - x2| + |y1 - y2|` without overflowing for any two points.
- No method modifies `self`.

## Docs

- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [Anonymous Struct Literals](https://ziglang.org/documentation/0.17.1/#Anonymous-Struct-Literals)
- [@abs](https://ziglang.org/documentation/0.17.1/#abs)

## Done When

- `zig build test -Dmodule=04 -Dtask=01` passes.
