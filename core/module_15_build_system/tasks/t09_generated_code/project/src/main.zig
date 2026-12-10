const std = @import("std");
const units = @import("units");
const build_info = @import("build_info");

extern fn checksum(text: [*:0]const u8) c_uint;

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    const writer = &stdout.interface;

    if (args.len == 2 and std.mem.eql(u8, args[1], "--info")) {
        const unit_count = @typeInfo(units.Unit).@"enum".field_names.len;
        try writer.print("{s} ({s}), {d} units\n", .{ build_info.name, build_info.optimize, unit_count });
    } else if (args.len == 3 and std.mem.eql(u8, args[1], "--checksum")) {
        try writer.print("{d}\n", .{checksum(args[2])});
    } else if (args.len == 4) {
        const value = try std.fmt.parseFloat(f64, args[1]);
        const from = std.meta.stringToEnum(units.Unit, args[2]) orelse return error.UnknownUnit;
        const to = std.meta.stringToEnum(units.Unit, args[3]) orelse return error.UnknownUnit;
        const result = value * units.meters[@backingInt(from)] / units.meters[@backingInt(to)];
        try writer.print("{d} {t} = {d:.3} {t}\n", .{ value, from, result, to });
    } else {
        std.process.fatal("usage: convert <value> <from> <to> | --info | --checksum <text>", .{});
    }
    try writer.flush();
}
