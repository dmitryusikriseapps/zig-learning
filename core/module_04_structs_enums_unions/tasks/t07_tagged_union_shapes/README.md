# T07: Tagged Union Shapes

## Description

Represent circles, rectangles and triangles as one tagged union and compute their measurements.

## Requirements

- `Kind` is an enum with the tags `circle`, `rectangle`, `triangle`.
- `Rectangle` is a struct with fields `width: f64` and `height: f64`.
- `Triangle` is a struct with the side lengths `a: f64`, `b: f64` and `c: f64`.
- `Shape` is `union(Kind)` with the payloads `circle: f64` (the radius), `rectangle: Rectangle` and `triangle: Triangle`.
- `kind(self: Shape) Kind` returns the active tag.
- `area(self: Shape) f64` returns the area; a triangle's area follows Heron's formula.
- `perimeter(self: Shape) f64` returns the perimeter; a circle's perimeter is its circumference.
- `scaled(self: Shape, factor: f64) Shape` returns a shape of the same kind with every length multiplied by `factor`.
- `totalArea(shapes: []const Shape) f64` returns the sum of all areas, `0` for an empty slice.
- `largest(shapes: []const Shape) ?Shape` returns the shape with the greatest area, the first one on ties, or `null` for an empty slice.
- Callers guarantee non-negative lengths and triangle sides that form a triangle.

## Docs

- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [union](https://ziglang.org/documentation/0.17.1/#union)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [Type Coercion: Unions and Enums](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Unions-and-Enums)
- [Anonymous Union Literals](https://ziglang.org/documentation/0.17.1/#Anonymous-Union-Literals)
- [@sqrt](https://ziglang.org/documentation/0.17.1/#sqrt)
- [std.math.pi](https://ziglang.org/documentation/0.17.1/std/#std.math.pi)

## Done When

- `zig build test -Dmodule=04 -Dtask=07` passes.
