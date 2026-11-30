# T02: Rectangle Methods

## Description

Query and modify an axis-aligned rectangle through value and pointer receivers.

## Requirements

- `Rect` is a struct with fields `x: i32`, `y: i32`, `width: u32` and `height: u32`; `(x, y)` is the top-left corner and `y` grows downward.
- `area(self: Rect) u64` returns `width * height` without overflowing.
- `contains(self: Rect, px: i32, py: i32) bool` returns whether `x <= px < x + width` and `y <= py < y + height`, without overflowing.
- `intersects(self: Rect, other: Rect) bool` returns whether the two rectangles share at least one point; a rectangle with zero width or height intersects nothing.
- `translate(self: *Rect, dx: i32, dy: i32) void` moves the rectangle by `(dx, dy)`. Callers guarantee no overflow.
- `grow(self: *Rect, amount: u16) void` moves every edge outward by `amount`. Callers guarantee no overflow.
- `scaled(self: Rect, factor: u16) Rect` returns a rectangle with the same corner and both sizes multiplied by `factor`, leaving `self` unchanged. Callers guarantee no overflow.

## Docs

- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Pass-by-value Parameters](https://ziglang.org/documentation/0.17.1/#Pass-by-value-Parameters)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [Integers](https://ziglang.org/documentation/0.17.1/#Integers)

## Done When

- `zig build test -Dmodule=04 -Dtask=02` passes.
