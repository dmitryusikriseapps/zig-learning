const std = @import("std");
const solution = @import("solution.zig");
const Mode = solution.Mode;
const Rwx = solution.Rwx;

const rwx = Rwx{ .read = true, .write = true, .execute = true };
const r_x = Rwx{ .read = true, .execute = true };
const r = Rwx{ .read = true };

test "fromBits splits octal digits" {
    const mode = Mode.fromBits(0o754);
    try std.testing.expectEqual(rwx, mode.owner);
    try std.testing.expectEqual(r_x, mode.group);
    try std.testing.expectEqual(r, mode.other);
}

test "fromBits of zero has no permissions" {
    try std.testing.expectEqual(Mode{}, Mode.fromBits(0));
}

test "toBits joins octal digits" {
    try std.testing.expectEqual(@as(u9, 0o400), (Mode{ .owner = r }).toBits());
    try std.testing.expectEqual(@as(u9, 0o750), (Mode{ .owner = rwx, .group = r_x }).toBits());
    try std.testing.expectEqual(@as(u9, 0), (Mode{}).toBits());
}

test "toBits inverts fromBits" {
    try std.testing.expectEqual(@as(u9, 0o640), Mode.fromBits(0o640).toBits());
    try std.testing.expectEqual(@as(u9, 0o777), Mode.fromBits(0o777).toBits());
    try std.testing.expectEqual(@as(u9, 0o001), Mode.fromBits(0o001).toBits());
}

test "get returns each class" {
    const mode = Mode.fromBits(0o751);
    try std.testing.expectEqual(rwx, mode.get(.owner));
    try std.testing.expectEqual(r_x, mode.get(.group));
    try std.testing.expectEqual(Rwx{ .execute = true }, mode.get(.other));
}

test "set replaces one class" {
    var mode = Mode.fromBits(0o700);
    mode.set(.group, r);
    try std.testing.expectEqual(@as(u9, 0o740), mode.toBits());
    mode.set(.owner, .{});
    try std.testing.expectEqual(@as(u9, 0o040), mode.toBits());
    mode.set(.other, rwx);
    try std.testing.expectEqual(@as(u9, 0o047), mode.toBits());
}

test "allows checks single permissions" {
    const mode = Mode.fromBits(0o754);
    try std.testing.expect(mode.allows(.owner, .write));
    try std.testing.expect(!mode.allows(.group, .write));
    try std.testing.expect(mode.allows(.group, .execute));
    try std.testing.expect(mode.allows(.other, .read));
    try std.testing.expect(!mode.allows(.other, .execute));
}

test "allows nothing for an empty mode" {
    const mode = Mode{};
    try std.testing.expect(!mode.allows(.owner, .read));
    try std.testing.expect(!mode.allows(.other, .execute));
}

test "withoutWrite clears every write bit" {
    try std.testing.expectEqual(@as(u9, 0o555), Mode.fromBits(0o777).withoutWrite().toBits());
    try std.testing.expectEqual(@as(u9, 0o444), Mode.fromBits(0o644).withoutWrite().toBits());
    try std.testing.expectEqual(@as(u9, 0o000), Mode.fromBits(0o222).withoutWrite().toBits());
}

test "withoutWrite leaves the original unchanged" {
    const mode = Mode.fromBits(0o666);
    _ = mode.withoutWrite();
    try std.testing.expectEqual(@as(u9, 0o666), mode.toBits());
}
