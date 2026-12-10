const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    const writer = &stdout.interface;

    if (args.len == 1) {
        try writer.writeAll("Hello, world!\n");
    } else if (std.mem.eql(u8, args[1], "--help")) {
        try writer.writeAll("usage: greet [name...]\n");
    } else {
        for (args[1..]) |name| try writer.print("Hello, {s}!\n", .{name});
    }
    try writer.flush();
}
