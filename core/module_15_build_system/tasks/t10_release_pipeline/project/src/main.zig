const std = @import("std");
const calc = @import("calc");
const config = @import("config");

/// Writes the result of `expression` as one line, or the error name.
fn report(writer: *std.Io.Writer, expression: []const u8) std.Io.Writer.Error!void {
    const value = calc.evaluate(expression) catch |err| return writer.print("error: {t}\n", .{err});
    if (config.hex) {
        try writer.print("{d} (0x{x})\n", .{ value, value });
    } else {
        try writer.print("{d}\n", .{value});
    }
}

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    const writer = &stdout.interface;
    for (args[1..]) |arg| {
        if (std.mem.eql(u8, arg, "--version")) {
            try writer.print("calc {s}\n", .{config.version});
        } else {
            try report(writer, arg);
        }
    }
    try writer.flush();
}

test report {
    var buffer: [64]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try report(&writer, "6 7 *");
    try report(&writer, "1 0 /");
    const expected = if (config.hex) "42 (0x2a)\nerror: DivisionByZero\n" else "42\nerror: DivisionByZero\n";
    try std.testing.expectEqualStrings(expected, writer.buffered());
}
