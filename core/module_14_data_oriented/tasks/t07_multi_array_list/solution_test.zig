const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn spawnAll(monsters: *solution.Monsters) !void {
    _ = try solution.spawn(monsters, gpa, .goblin, 0, 0); // 0
    _ = try solution.spawn(monsters, gpa, .orc, 3, 4); // 1, distance 5
    _ = try solution.spawn(monsters, gpa, .troll, 10, 0); // 2, distance 10
    _ = try solution.spawn(monsters, gpa, .goblin, -1, 0); // 3, distance 1
    _ = try solution.spawn(monsters, gpa, .orc, 0, -6); // 4, distance 6
}

test "spawn appends monsters with full health" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), try solution.spawn(&monsters, gpa, .goblin, 1.5, 2.5));
    try std.testing.expectEqual(@as(usize, 1), try solution.spawn(&monsters, gpa, .orc, 0, 0));
    try std.testing.expectEqual(@as(usize, 2), try solution.spawn(&monsters, gpa, .troll, 0, 0));
    try std.testing.expectEqualSlices(u32, &.{ 30, 60, 120 }, monsters.items(.hp));
    try std.testing.expectEqual(solution.Monster{ .hp = 30, .x = 1.5, .y = 2.5, .kind = .goblin }, monsters.get(0));
}

test "spawn reports allocation failure" {
    var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = 0 });
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(failing.allocator());
    try std.testing.expectError(error.OutOfMemory, solution.spawn(&monsters, failing.allocator(), .orc, 0, 0));
    try std.testing.expectEqual(@as(usize, 0), monsters.len);
}

test "totalHp and countKind read single columns" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try std.testing.expectEqual(@as(u64, 0), solution.totalHp(&monsters));
    try std.testing.expectEqual(@as(usize, 0), solution.countKind(&monsters, .orc));
    try spawnAll(&monsters);
    try std.testing.expectEqual(@as(u64, 300), solution.totalHp(&monsters));
    try std.testing.expectEqual(@as(usize, 2), solution.countKind(&monsters, .goblin));
    try std.testing.expectEqual(@as(usize, 2), solution.countKind(&monsters, .orc));
    try std.testing.expectEqual(@as(usize, 1), solution.countKind(&monsters, .troll));
}

test "damageInRadius hits monsters inside or on the circle" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try spawnAll(&monsters);
    try std.testing.expectEqual(@as(usize, 3), solution.damageInRadius(&monsters, 0, 0, 5, 40));
    try std.testing.expectEqualSlices(u32, &.{ 0, 20, 120, 0, 60 }, monsters.items(.hp));
    try std.testing.expectEqual(@as(usize, 0), solution.damageInRadius(&monsters, 100, 100, 1, 40));
    try std.testing.expectEqual(@as(usize, 1), solution.damageInRadius(&monsters, 10, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 119), monsters.items(.hp)[2]);
}

test "removeDead drops dead monsters and keeps the order" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try spawnAll(&monsters);
    _ = solution.damageInRadius(&monsters, 0, 0, 5, 40);
    try std.testing.expectEqual(@as(usize, 2), solution.removeDead(&monsters));
    try std.testing.expectEqual(@as(usize, 3), monsters.len);
    try std.testing.expectEqualSlices(u32, &.{ 20, 120, 60 }, monsters.items(.hp));
    try std.testing.expectEqualSlices(solution.Kind, &.{ .orc, .troll, .orc }, monsters.items(.kind));
    try std.testing.expectEqualSlices(f32, &.{ 3, 10, 0 }, monsters.items(.x));
    try std.testing.expectEqualSlices(f32, &.{ 4, 0, -6 }, monsters.items(.y));
    try std.testing.expectEqual(@as(usize, 0), solution.removeDead(&monsters));
}

test "removeDead can empty the list" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), solution.removeDead(&monsters));
    try spawnAll(&monsters);
    _ = solution.damageInRadius(&monsters, 0, 0, 100, 1000);
    try std.testing.expectEqual(@as(usize, 5), solution.removeDead(&monsters));
    try std.testing.expectEqual(@as(usize, 0), monsters.len);
}

test "sortByHpDescending moves every column together and is stable" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try spawnAll(&monsters);
    solution.sortByHpDescending(&monsters);
    try std.testing.expectEqualSlices(u32, &.{ 120, 60, 60, 30, 30 }, monsters.items(.hp));
    try std.testing.expectEqualSlices(solution.Kind, &.{ .troll, .orc, .orc, .goblin, .goblin }, monsters.items(.kind));
    try std.testing.expectEqualSlices(f32, &.{ 10, 3, 0, 0, -1 }, monsters.items(.x));
    try std.testing.expectEqualSlices(f32, &.{ 0, 4, -6, 0, 0 }, monsters.items(.y));
}

test "nearest finds the closest monster" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try std.testing.expectEqual(@as(?usize, null), solution.nearest(&monsters, 0, 0));
    try spawnAll(&monsters);
    try std.testing.expectEqual(@as(?usize, 0), solution.nearest(&monsters, 0.1, 0));
    try std.testing.expectEqual(@as(?usize, 2), solution.nearest(&monsters, 9, 1));
    try std.testing.expectEqual(@as(?usize, 4), solution.nearest(&monsters, 0, -100));
}

test "nearest returns the first monster on a tie" {
    var monsters: solution.Monsters = .empty;
    defer monsters.deinit(gpa);
    try spawnAll(&monsters);
    try std.testing.expectEqual(@as(?usize, 0), solution.nearest(&monsters, -0.5, 0));
}
