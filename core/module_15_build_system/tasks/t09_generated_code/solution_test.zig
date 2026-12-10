const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;
const project_dir = task_env.task_dir ++ "/project";

/// Runs `zig build <args>` in `project/` and returns its standard output, which the caller frees.
/// Fails, showing the standard error of the build, when it does not exit with code 0.
fn zigBuild(args: []const []const u8) ![]u8 {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build" });
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{ .argv = argv.items, .cwd = .{ .path = project_dir } });
    defer gpa.free(result.stderr);
    errdefer gpa.free(result.stdout);
    const ok = switch (result.term) {
        .exited => |code| code == 0,
        else => false,
    };
    if (!ok) {
        std.debug.print("zig build failed:\n{s}\n", .{result.stderr});
        return error.BuildFailed;
    }
    return result.stdout;
}

fn expectRun(args: []const []const u8, expected: []const u8) !void {
    const out = try zigBuild(args);
    defer gpa.free(out);
    try std.testing.expectEqualStrings(expected, out);
}

test "convert uses the generated unit table" {
    try expectRun(&.{ "run", "--", "3", "km", "mi" }, "3 km = 1.864 mi\n");
    try expectRun(&.{ "run", "--", "12", "in", "cm" }, "12 in = 30.480 cm\n");
    try expectRun(&.{ "run", "--", "1", "mm", "m" }, "1 mm = 0.001 m\n");
}

test "build_info reports the optimize mode" {
    try expectRun(&.{ "run", "--", "--info" }, "convert (debug), 7 units\n");
    try expectRun(&.{ "run", "-Doptimize=ReleaseSafe", "--", "--info" }, "convert (safe), 7 units\n");
}

test "checksum comes from the C source compiled with CHECKSUM_SEED=7" {
    for ([_][]const u8{ "hello", "", "zig build" }) |text| {
        var expected: u32 = 7;
        for (text) |c| expected = expected *% 31 +% c;
        const line = try std.fmt.allocPrint(gpa, "{d}\n", .{expected});
        defer gpa.free(line);
        try expectRun(&.{ "run", "--", "--checksum", text }, line);
    }
}

test "the generator runs on the host when cross-compiling" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const prefix = try tmp.dir.realPathFileAlloc(io, ".", gpa);
    defer gpa.free(prefix);
    const out = try zigBuild(&.{ "--prefix", prefix, "-Dtarget=x86_64-linux-musl" });
    defer gpa.free(out);
    const bytes = try tmp.dir.readFileAlloc(io, "bin/convert", gpa, .limited(64 << 20));
    defer gpa.free(bytes);
    try std.testing.expectEqualStrings("\x7fELF", bytes[0..4]);
    try std.testing.expectEqual(@as(u16, 62), std.mem.readInt(u16, bytes[18..20], .little));
}
