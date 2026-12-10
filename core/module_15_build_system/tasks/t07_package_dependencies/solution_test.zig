const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;
const project_dir = task_env.task_dir ++ "/project";
const mathlib_dir = project_dir ++ "/deps/mathlib";

/// Runs `zig build <args>` in `cwd` and returns its standard output, which the caller frees.
/// Fails, showing the standard error of the build, when it does not exit with code 0.
fn zigBuildIn(cwd: []const u8, args: []const []const u8) ![]u8 {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build" });
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{ .argv = argv.items, .cwd = .{ .path = cwd } });
    defer gpa.free(result.stderr);
    errdefer gpa.free(result.stdout);
    const ok = switch (result.term) {
        .exited => |code| code == 0,
        else => false,
    };
    if (!ok) {
        std.debug.print("zig build failed in {s}:\n{s}\n", .{ cwd, result.stderr });
        return error.BuildFailed;
    }
    return result.stdout;
}

fn expectRun(args: []const []const u8, expected: []const u8) !void {
    const out = try zigBuildIn(project_dir, args);
    defer gpa.free(out);
    try std.testing.expectEqualStrings(expected, out);
}

fn expectContains(haystack: []const u8, needle: []const u8) !void {
    if (std.mem.find(u8, haystack, needle) == null) {
        std.debug.print("'{s}' is missing in:\n{s}\n", .{ needle, haystack });
        return error.TextMissing;
    }
}

test "build.zig.zon declares mathlib as a path dependency" {
    const Manifest = struct {
        dependencies: struct { mathlib: struct { path: []const u8 } },
    };
    var arena: std.heap.ArenaAllocator = .init(gpa);
    defer arena.deinit();
    const source = try std.Io.Dir.cwd().readFileAllocOptions(io, project_dir ++ "/build.zig.zon", arena.allocator(), .limited(1 << 16), .of(u8), 0);
    var diagnostics: std.zon.parse.Diagnostics = undefined;
    const manifest = std.zon.parse.fromSlice(Manifest, .{
        .gpa = gpa,
        .arena = arena.allocator(),
        .source = source,
        .diagnostics = &diagnostics,
        .ignore_unknown_fields = true,
    }) catch |err| {
        std.debug.print("{f}\n", .{diagnostics.fmt("build.zig.zon")});
        return err;
    };
    try std.testing.expectEqualStrings("deps/mathlib", manifest.dependencies.mathlib.path);
}

test "calc wraps by default, using mathlib's default option" {
    try expectRun(&.{ "run", "--", "2147483647", "2" },
        \\2147483647 + 2 = -2147483647 (wrap)
        \\2147483647 * 2 = -2 (wrap)
        \\
    );
}

test "-Doverflow is passed to the dependency" {
    try expectRun(&.{ "run", "-Doverflow=saturate", "--", "2147483647", "2" },
        \\2147483647 + 2 = 2147483647 (saturate)
        \\2147483647 * 2 = 2147483647 (saturate)
        \\
    );
    try expectRun(&.{ "run", "-Doverflow=wrap", "--", "-5", "7" },
        \\-5 + 7 = 2 (wrap)
        \\-5 * 7 = -35 (wrap)
        \\
    );
}

test "the help of both packages lists their overflow option" {
    const calc_help = try zigBuildIn(project_dir, &.{"--help"});
    defer gpa.free(calc_help);
    try expectContains(calc_help, "-Doverflow=[enum]            Overflow policy passed to mathlib");
    const mathlib_help = try zigBuildIn(mathlib_dir, &.{"--help"});
    defer gpa.free(mathlib_help);
    try expectContains(mathlib_help, "-Doverflow=[enum]            Overflow policy of add and mul");
    try expectContains(mathlib_help, "  test                         Run mathlib tests");
}

test "mathlib builds and tests on its own" {
    const wrap = try zigBuildIn(mathlib_dir, &.{"test"});
    defer gpa.free(wrap);
    const saturate = try zigBuildIn(mathlib_dir, &.{ "test", "-Doverflow=saturate" });
    defer gpa.free(saturate);
}
