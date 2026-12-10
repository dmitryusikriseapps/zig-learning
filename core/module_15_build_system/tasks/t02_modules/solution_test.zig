const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;
const project_dir = task_env.task_dir ++ "/project";

const Output = struct {
    stdout: []u8,
    stderr: []u8,

    fn deinit(self: Output) void {
        gpa.free(self.stdout);
        gpa.free(self.stderr);
    }
};

/// Runs `argv` in `cwd` and returns its output. Fails, showing its standard error, when it does
/// not exit with code 0.
fn run(argv: []const []const u8, cwd: []const u8) !Output {
    const result = try std.process.run(gpa, io, .{ .argv = argv, .cwd = .{ .path = cwd } });
    const output: Output = .{ .stdout = result.stdout, .stderr = result.stderr };
    errdefer output.deinit();
    const ok = switch (result.term) {
        .exited => |code| code == 0,
        else => false,
    };
    if (!ok) {
        std.debug.print("{s} failed:\n{s}\n", .{ argv[0], result.stderr });
        return error.CommandFailed;
    }
    return output;
}

/// Runs `zig build <args>` in `project/`.
fn zigBuild(args: []const []const u8) !Output {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build" });
    try argv.appendSlice(gpa, args);
    return run(argv.items, project_dir);
}

test "the test step runs the tests of every module" {
    const out = try zigBuild(&.{ "test", "--summary", "all" });
    defer out.deinit();
    for ([_][]const u8{ "run test charset", "run test textkit", "run test wordstat" }) |step| {
        if (std.mem.find(u8, out.stderr, step) == null) {
            std.debug.print("'{s}' is missing in the build summary:\n{s}\n", .{ step, out.stderr });
            return error.MissingTestStep;
        }
    }
}

test "the installed wordstat uses textkit" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const prefix = try tmp.dir.realPathFileAlloc(io, ".", gpa);
    defer gpa.free(prefix);

    const build = try zigBuild(&.{ "--prefix", prefix });
    defer build.deinit();
    try std.testing.expectEqualStrings("", build.stdout);

    const exe = try std.fs.path.join(gpa, &.{ prefix, "bin", "wordstat" });
    defer gpa.free(exe);
    const out = try run(&.{ exe, "one two, three", "", "don't stop" }, prefix);
    defer out.deinit();
    try std.testing.expectEqualStrings(
        "3 words, longest: three\n0 words, longest: \n2 words, longest: don't\n",
        out.stdout,
    );
}
