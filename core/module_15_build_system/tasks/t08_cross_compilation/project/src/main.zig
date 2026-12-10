const std = @import("std");
const builtin = @import("builtin");

pub fn main(init: std.process.Init) !void {
    var buffer: [64]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("hello from {t}-{t}\n", .{ builtin.target.cpu.arch, builtin.target.os.tag });
    try stdout.interface.flush();
}
