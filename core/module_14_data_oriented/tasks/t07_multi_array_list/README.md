# T07: MultiArrayList

## Description

Store monsters as a struct of arrays with `std.MultiArrayList`, so each operation touches only the columns it needs.

## Requirements

- `Kind` is an enum with the tags `goblin`, `orc`, `troll`.
- `Monster` is a struct with the fields `hp: u32`, `x: f32`, `y: f32`, `kind: Kind`.
- `Monsters` is `std.MultiArrayList(Monster)`.
- `spawn(monsters: *Monsters, gpa: std.mem.Allocator, kind: Kind, x: f32, y: f32) std.mem.Allocator.Error!usize` appends a monster at `x`, `y` with full health (`goblin` 30, `orc` 60, `troll` 120) and returns its index. On allocation failure nothing is appended.
- `totalHp(monsters: *const Monsters) u64` returns the sum of all `hp` values. It reads only the `hp` column.
- `countKind(monsters: *const Monsters, kind: Kind) usize` returns the number of monsters of `kind`. It reads only the `kind` column.
- `damageInRadius(monsters: *Monsters, cx: f32, cy: f32, radius: f32, amount: u32) usize` subtracts `amount` from the `hp` of every monster whose distance to `cx`, `cy` is at most `radius`, stopping at `0`, and returns the number of monsters hit. It reads only `x`, `y` and `hp`, walking the three columns together.
- `removeDead(monsters: *Monsters) usize` removes every monster with `hp == 0`, keeps the order of the others, and returns how many were removed. Capacity is kept.
- `sortByHpDescending(monsters: *Monsters) void` sorts the monsters by `hp` from highest to lowest; monsters with equal `hp` keep their previous order. Every column moves together.
- `nearest(monsters: *const Monsters, x: f32, y: f32) ?usize` returns the index of the monster closest to `x`, `y`, the lowest index on a tie, or `null` when there are no monsters.

## Docs

- [std.MultiArrayList](https://ziglang.org/documentation/0.17.1/std/#std.MultiArrayList)
- [Enum Literals](https://ziglang.org/documentation/0.17.1/#Enum-Literals)
- [for](https://ziglang.org/documentation/0.17.1/#for)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)

## Done When

- `zig build test -Dmodule=14 -Dtask=07` passes.
