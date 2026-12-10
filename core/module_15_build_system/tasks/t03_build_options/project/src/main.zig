const std = @import("std");
const config = @import("config");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const name = if (args.len > 1) args[1] else "world";

    var line_buffer: [256]u8 = undefined;
    const line = try std.fmt.bufPrint(&line_buffer, "{s}, {s}!", .{ config.greeting, name });
    if (config.shout) _ = std.ascii.upperString(line, line);

    var buffer: [1024]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    const writer = &stdout.interface;
    for (0..config.repeat) |_| {
        switch (config.style) {
            .plain => try writer.print("{s}\n", .{line}),
            .box => {
                try writeBorder(writer, line.len);
                try writer.print("| {s} |\n", .{line});
                try writeBorder(writer, line.len);
            },
            .underline => {
                try writer.print("{s}\n", .{line});
                try writer.splatByteAll('=', line.len);
                try writer.writeByte('\n');
            },
        }
    }
    try writer.flush();
}

fn writeBorder(writer: *std.Io.Writer, len: usize) std.Io.Writer.Error!void {
    try writer.writeByte('+');
    try writer.splatByteAll('-', len + 2);
    try writer.writeAll("+\n");
}
