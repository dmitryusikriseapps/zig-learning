const std = @import("std");

/// The kinds of monster.
pub const Kind = enum { goblin, orc, troll };

/// One monster; stored field by field in `Monsters`.
pub const Monster = struct {
    hp: u32,
    x: f32,
    y: f32,
    kind: Kind,
};

/// Monsters stored as a struct of arrays.
pub const Monsters = std.MultiArrayList(Monster);

/// Appends a monster of `kind` at `x`, `y` with full health and returns its index.
pub fn spawn(monsters: *Monsters, gpa: std.mem.Allocator, kind: Kind, x: f32, y: f32) std.mem.Allocator.Error!usize {
    _ = monsters;
    _ = gpa;
    _ = kind;
    _ = x;
    _ = y;
    @panic("TODO");
}

/// Returns the sum of the health of all monsters.
pub fn totalHp(monsters: *const Monsters) u64 {
    _ = monsters;
    @panic("TODO");
}

/// Returns the number of monsters of `kind`.
pub fn countKind(monsters: *const Monsters, kind: Kind) usize {
    _ = monsters;
    _ = kind;
    @panic("TODO");
}

/// Subtracts `amount` from the health of every monster within `radius` of `cx`, `cy` and returns how many were hit.
pub fn damageInRadius(monsters: *Monsters, cx: f32, cy: f32, radius: f32, amount: u32) usize {
    _ = monsters;
    _ = cx;
    _ = cy;
    _ = radius;
    _ = amount;
    @panic("TODO");
}

/// Removes every monster with zero health, keeping the order of the others, and returns how many were removed.
pub fn removeDead(monsters: *Monsters) usize {
    _ = monsters;
    @panic("TODO");
}

/// Sorts the monsters by health from highest to lowest; equal health keeps the previous order.
pub fn sortByHpDescending(monsters: *Monsters) void {
    _ = monsters;
    @panic("TODO");
}

/// Returns the index of the monster closest to `x`, `y`, or `null` when there are none.
pub fn nearest(monsters: *const Monsters, x: f32, y: f32) ?usize {
    _ = monsters;
    _ = x;
    _ = y;
    @panic("TODO");
}
