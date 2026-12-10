const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const System = solution.System;
const Handle = solution.Handle;

test "spawn returns handles and get returns copies" {
    try std.testing.expectEqual(8, @bitSizeOf(solution.Flags));
    try std.testing.expectEqual(@as(u8, 0b101), @as(u8, @bitCast(solution.Flags{ .frozen = true, .glow = true })));
    try std.testing.expectEqual(32, @bitSizeOf(Handle));
    try std.testing.expectEqual(8, solution.lanes);
    try std.testing.expectEqual(65536, solution.max_particles);
    var system: System = .{};
    defer system.deinit(gpa);
    const a = try system.spawn(gpa, .{ .x = 1, .y = 2, .vx = 3, .vy = 4 });
    const b = try system.spawn(gpa, .{ .x = 5, .y = 6, .vx = 0, .vy = 0, .flags = .{ .glow = true } });
    try std.testing.expectEqual(Handle{ .index = 0, .generation = 0 }, a);
    try std.testing.expectEqual(Handle{ .index = 1, .generation = 0 }, b);
    try std.testing.expectEqual(@as(usize, 2), system.count());
    try std.testing.expectEqual(solution.Particle{ .x = 1, .y = 2, .vx = 3, .vy = 4 }, system.get(a).?);
    try std.testing.expect(system.get(b).?.flags.glow);
    try std.testing.expectEqual(@as(?solution.Particle, null), system.get(.{ .index = 2, .generation = 0 }));
}

test "despawn keeps the other handles valid" {
    var system: System = .{};
    defer system.deinit(gpa);
    var handles: [5]Handle = undefined;
    for (&handles, 0..) |*handle, i| {
        const f: f32 = @floatFromInt(i);
        handle.* = try system.spawn(gpa, .{ .x = f, .y = 10 * f, .vx = 0, .vy = 0 });
    }
    try std.testing.expect(system.despawn(handles[1]));
    try std.testing.expect(!system.despawn(handles[1]));
    try std.testing.expect(!system.contains(handles[1]));
    try std.testing.expectEqual(@as(usize, 4), system.count());
    for ([_]usize{ 0, 2, 3, 4 }) |i| {
        const f: f32 = @floatFromInt(i);
        try std.testing.expectEqual(f, system.get(handles[i]).?.x);
        try std.testing.expectEqual(10 * f, system.get(handles[i]).?.y);
    }
    try std.testing.expect(system.despawn(handles[4]));
    try std.testing.expect(system.despawn(handles[0]));
    try std.testing.expectEqual(@as(f32, 3), system.get(handles[3]).?.x);
    try std.testing.expectEqual(@as(usize, 2), system.count());
}

test "spawn reuses the most recently freed slot with a new generation" {
    var system: System = .{};
    defer system.deinit(gpa);
    const a = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 });
    const b = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 });
    _ = system.despawn(a);
    _ = system.despawn(b);
    try std.testing.expectEqual(Handle{ .index = 1, .generation = 1 }, try system.spawn(gpa, .{ .x = 7, .y = 0, .vx = 0, .vy = 0 }));
    try std.testing.expectEqual(Handle{ .index = 0, .generation = 1 }, try system.spawn(gpa, .{ .x = 8, .y = 0, .vx = 0, .vy = 0 }));
    try std.testing.expectEqual(Handle{ .index = 2, .generation = 0 }, try system.spawn(gpa, .{ .x = 9, .y = 0, .vx = 0, .vy = 0 }));
    try std.testing.expect(!system.contains(a));
    try std.testing.expectEqual(@as(f32, 8), system.get(.{ .index = 0, .generation = 1 }).?.x);
}

test "step moves particles and leaves frozen ones in place" {
    var system: System = .{};
    defer system.deinit(gpa);
    const moving = try system.spawn(gpa, .{ .x = 5, .y = 5, .vx = 2, .vy = -4 });
    const frozen = try system.spawn(gpa, .{ .x = 5, .y = 5, .vx = 2, .vy = -4, .flags = .{ .frozen = true } });
    system.step(0.5, 100, 100);
    try std.testing.expectEqual(@as(f32, 6), system.get(moving).?.x);
    try std.testing.expectEqual(@as(f32, 3), system.get(moving).?.y);
    try std.testing.expectEqual(@as(f32, 5), system.get(frozen).?.x);
    try std.testing.expectEqual(@as(f32, 5), system.get(frozen).?.y);
}

test "step updates full vector chunks and the tail" {
    var system: System = .{};
    defer system.deinit(gpa);
    var handles: [21]Handle = undefined;
    for (&handles, 0..) |*handle, i| {
        const f: f32 = @floatFromInt(i);
        handle.* = try system.spawn(gpa, .{
            .x = 50,
            .y = 50,
            .vx = f,
            .vy = -f,
            .flags = .{ .frozen = i % 3 == 0 },
        });
    }
    system.step(0.25, 100, 100);
    system.step(0.25, 100, 100);
    for (handles, 0..) |handle, i| {
        const f: f32 = @floatFromInt(i);
        const particle = system.get(handle).?;
        const moved: f32 = if (i % 3 == 0) 0 else f * 0.5;
        try std.testing.expectEqual(50 + moved, particle.x);
        try std.testing.expectEqual(50 - moved, particle.y);
    }
}

test "step bounces particles off the edges" {
    var system: System = .{};
    defer system.deinit(gpa);
    const right = try system.spawn(gpa, .{ .x = 9, .y = 5, .vx = 4, .vy = 0, .flags = .{ .bounce = true } });
    const left = try system.spawn(gpa, .{ .x = 1, .y = 5, .vx = -4, .vy = 0, .flags = .{ .bounce = true } });
    const corner = try system.spawn(gpa, .{ .x = 1, .y = 19, .vx = -4, .vy = 4, .flags = .{ .bounce = true } });
    const edge = try system.spawn(gpa, .{ .x = 8, .y = 18, .vx = 4, .vy = 4, .flags = .{ .bounce = true } });
    system.step(0.5, 10, 20);
    try std.testing.expectEqual(solution.Particle{ .x = 10, .y = 5, .vx = -4, .vy = 0, .flags = .{ .bounce = true } }, system.get(right).?);
    try std.testing.expectEqual(solution.Particle{ .x = 0, .y = 5, .vx = 4, .vy = 0, .flags = .{ .bounce = true } }, system.get(left).?);
    try std.testing.expectEqual(solution.Particle{ .x = 0, .y = 20, .vx = 4, .vy = -4, .flags = .{ .bounce = true } }, system.get(corner).?);
    try std.testing.expectEqual(solution.Particle{ .x = 10, .y = 20, .vx = 4, .vy = 4, .flags = .{ .bounce = true } }, system.get(edge).?);
}

test "step despawns particles that leave without bounce" {
    var system: System = .{};
    defer system.deinit(gpa);
    const leaving = try system.spawn(gpa, .{ .x = 9, .y = 5, .vx = 4, .vy = 0 });
    const staying = try system.spawn(gpa, .{ .x = 5, .y = 5, .vx = 1, .vy = 1 });
    const below = try system.spawn(gpa, .{ .x = 5, .y = 1, .vx = 0, .vy = -4 });
    const outside_frozen = try system.spawn(gpa, .{ .x = -50, .y = 5, .vx = 0, .vy = 0, .flags = .{ .frozen = true } });
    system.step(0.5, 10, 10);
    try std.testing.expect(!system.contains(leaving));
    try std.testing.expect(!system.contains(below));
    try std.testing.expect(system.contains(outside_frozen));
    try std.testing.expectEqual(@as(usize, 2), system.count());
    try std.testing.expectEqual(@as(f32, 5.5), system.get(staying).?.x);
    const reused = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 });
    try std.testing.expectEqual(@as(u16, 1), reused.generation);
}

test "step despawns many particles in one call" {
    var system: System = .{};
    defer system.deinit(gpa);
    var handles: [30]Handle = undefined;
    for (&handles, 0..) |*handle, i| {
        const f: f32 = @floatFromInt(i);
        handle.* = try system.spawn(gpa, .{ .x = f, .y = 0, .vx = if (i % 2 == 0) 100 else 0, .vy = 0 });
    }
    system.step(1, 50, 50);
    try std.testing.expectEqual(@as(usize, 15), system.count());
    for (handles, 0..) |handle, i| {
        try std.testing.expectEqual(i % 2 == 1, system.contains(handle));
        if (i % 2 == 1) try std.testing.expectEqual(@as(f32, @floatFromInt(i)), system.get(handle).?.x);
    }
}

test "countWithFlags matches every flag in the mask" {
    var system: System = .{};
    defer system.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), system.countWithFlags(.{}));
    _ = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 });
    _ = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0, .flags = .{ .glow = true } });
    _ = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0, .flags = .{ .glow = true, .bounce = true } });
    _ = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0, .flags = .{ .frozen = true, .bounce = true } });
    try std.testing.expectEqual(@as(usize, 4), system.countWithFlags(.{}));
    try std.testing.expectEqual(@as(usize, 2), system.countWithFlags(.{ .glow = true }));
    try std.testing.expectEqual(@as(usize, 2), system.countWithFlags(.{ .bounce = true }));
    try std.testing.expectEqual(@as(usize, 1), system.countWithFlags(.{ .glow = true, .bounce = true }));
    try std.testing.expectEqual(@as(usize, 0), system.countWithFlags(.{ .glow = true, .frozen = true }));
}

test "centroid averages all positions" {
    var system: System = .{};
    defer system.deinit(gpa);
    try std.testing.expectEqual(@as(?[2]f32, null), system.centroid());
    _ = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 });
    const b = try system.spawn(gpa, .{ .x = 4, .y = 2, .vx = 0, .vy = 0 });
    _ = try system.spawn(gpa, .{ .x = 2, .y = 7, .vx = 0, .vy = 0 });
    try std.testing.expectEqual([2]f32{ 2, 3 }, system.centroid().?);
    _ = system.despawn(b);
    try std.testing.expectEqual([2]f32{ 1, 3.5 }, system.centroid().?);
}

test "spawn fails when every slot is alive" {
    var system: System = .{};
    defer system.deinit(gpa);
    for (0..solution.max_particles) |_| _ = try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 });
    try std.testing.expectError(error.TooManyParticles, system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 }));
    try std.testing.expect(system.despawn(.{ .index = 40000, .generation = 0 }));
    try std.testing.expectEqual(Handle{ .index = 40000, .generation = 1 }, try system.spawn(gpa, .{ .x = 0, .y = 0, .vx = 0, .vy = 0 }));
}

fn spawnDespawnStep(allocator: std.mem.Allocator) !void {
    var system: System = .{};
    defer system.deinit(allocator);
    var handles: [12]Handle = undefined;
    for (&handles, 0..) |*handle, i| {
        const f: f32 = @floatFromInt(i);
        handle.* = try system.spawn(allocator, .{ .x = f, .y = f, .vx = 1, .vy = 1 });
    }
    for (handles[0..6]) |handle| _ = system.despawn(handle);
    for (0..9) |_| _ = try system.spawn(allocator, .{ .x = 1, .y = 1, .vx = 0, .vy = 0 });
    system.step(1, 100, 100);
    try std.testing.expectEqual(@as(usize, 15), system.count());
}

test "spawn does not leak under any allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, spawnDespawnStep, .{});
}
