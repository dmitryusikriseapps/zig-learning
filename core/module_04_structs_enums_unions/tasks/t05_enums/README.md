# T05: Enums

## Description

Model compass directions as an enum with methods and steer it with a list of turns.

## Requirements

- `Direction` is `enum(u2)` with the tags `north`, `east`, `south`, `west` in this order, backed by `0` to `3`.
- `turnRight(self: Direction) Direction` returns the direction 90° clockwise; `west` turns into `north`.
- `turnLeft(self: Direction) Direction` returns the direction 90° counter-clockwise; `north` turns into `west`.
- `opposite(self: Direction) Direction` returns the direction 180° away.
- `degrees(self: Direction) u16` returns `0`, `90`, `180` or `270` for `north`, `east`, `south`, `west`.
- `fromDegrees(angle: u16) ?Direction` returns the direction for `angle` modulo `360`, or `null` when that is not a multiple of `90`.
- `Turn` is an enum with the tags `left`, `right`, `back`.
- `navigate(start: Direction, turns: []const Turn) Direction` applies every turn in order and returns the final direction.

## Docs

- [enum](https://ziglang.org/documentation/0.17.1/#enum)
- [Enum Literals](https://ziglang.org/documentation/0.17.1/#Enum-Literals)
- [Switching with Enum Literals](https://ziglang.org/documentation/0.17.1/#Switching-with-Enum-Literals)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)
- [@fromBackingInt](https://ziglang.org/documentation/0.17.1/#fromBackingInt)
- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)

## Done When

- `zig build test -Dmodule=04 -Dtask=05` passes.
