const std = @import("std");
const mathlib = @import("mathlib");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len != 3) return error.ExpectedTwoNumbers;
    const a = try std.fmt.parseInt(i32, args[1], 10);
    const b = try std.fmt.parseInt(i32, args[2], 10);

    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    const writer = &stdout.interface;
    try writer.print("{d} + {d} = {d} ({t})\n", .{ a, b, mathlib.add(a, b), mathlib.overflow });
    try writer.print("{d} * {d} = {d} ({t})\n", .{ a, b, mathlib.mul(a, b), mathlib.overflow });
    try writer.flush();
}
