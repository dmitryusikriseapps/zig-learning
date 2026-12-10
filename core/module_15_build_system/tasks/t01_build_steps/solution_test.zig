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

/// A temporary installation prefix.
const Prefix = struct {
    tmp: std.testing.TmpDir,
    path: [:0]u8,

    fn init() !Prefix {
        var tmp = std.testing.tmpDir(.{});
        errdefer tmp.cleanup();
        return .{ .tmp = tmp, .path = try tmp.dir.realPathFileAlloc(io, ".", gpa) };
    }

    fn deinit(self: *Prefix) void {
        gpa.free(self.path);
        self.tmp.cleanup();
    }

    fn exists(self: *const Prefix, sub_path: []const u8) bool {
        self.tmp.dir.access(io, sub_path, .{}) catch return false;
        return true;
    }

    fn read(self: *const Prefix, sub_path: []const u8) ![]u8 {
        return self.tmp.dir.readFileAlloc(io, sub_path, gpa, .limited(1 << 20));
    }

    /// Runs the installed `bin/greet` with `args` and returns its standard output.
    fn runGreet(self: *const Prefix, args: []const []const u8) ![]u8 {
        const exe = try std.fs.path.join(gpa, &.{ self.path, "bin", "greet" });
        defer gpa.free(exe);
        var argv: std.ArrayList([]const u8) = .empty;
        defer argv.deinit(gpa);
        try argv.append(gpa, exe);
        try argv.appendSlice(gpa, args);
        const result = try std.process.run(gpa, io, .{ .argv = argv.items });
        defer gpa.free(result.stderr);
        try std.testing.expect(result.term == .exited and result.term.exited == 0);
        return result.stdout;
    }
};

fn expectStep(list: []const u8, name: []const u8, description: []const u8) !void {
    var lines = std.mem.tokenizeScalar(u8, list, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, " ");
        const end = std.mem.findScalar(u8, trimmed, ' ') orelse trimmed.len;
        if (!std.mem.eql(u8, trimmed[0..end], name)) continue;
        try std.testing.expectEqualStrings(description, std.mem.trim(u8, trimmed[end..], " "));
        return;
    }
    std.debug.print("step '{s}' is missing in:\n{s}\n", .{ name, list });
    return error.MissingStep;
}

test "the build lists its steps with descriptions" {
    const list = try zigBuild(&.{"--list-steps"});
    defer gpa.free(list);
    try expectStep(list, "run", "Run greet");
    try expectStep(list, "usage", "Install the usage text");
    try expectStep(list, "all", "Install greet and the usage text");
}

test "the default step installs only greet" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "--prefix", prefix.path, "-Dtarget=native" });
    defer gpa.free(out);
    try std.testing.expectEqualStrings("", out);
    try std.testing.expect(!prefix.exists("share"));
    const greeting = try prefix.runGreet(&.{});
    defer gpa.free(greeting);
    try std.testing.expectEqualStrings("Hello, world!\n", greeting);
}

test "run installs greet and passes the arguments after --" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "run", "--prefix", prefix.path, "--", "Ann", "Bob" });
    defer gpa.free(out);
    try std.testing.expectEqualStrings("Hello, Ann!\nHello, Bob!\n", out);
    try std.testing.expect(prefix.exists("bin/greet"));
    try std.testing.expect(!prefix.exists("share"));

    const no_args = try zigBuild(&.{ "run", "--prefix", prefix.path });
    defer gpa.free(no_args);
    try std.testing.expectEqualStrings("Hello, world!\n", no_args);
}

test "usage installs only the captured help text" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "usage", "--prefix", prefix.path });
    defer gpa.free(out);
    try std.testing.expectEqualStrings("", out);
    const usage = try prefix.read("share/greet/usage.txt");
    defer gpa.free(usage);
    try std.testing.expectEqualStrings("usage: greet [name...]\n", usage);
    try std.testing.expect(!prefix.exists("bin"));
}

test "all installs greet and the usage text in any optimize mode" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "all", "--prefix", prefix.path, "-Doptimize=ReleaseSmall" });
    defer gpa.free(out);
    try std.testing.expectEqualStrings("", out);
    const usage = try prefix.read("share/greet/usage.txt");
    defer gpa.free(usage);
    try std.testing.expectEqualStrings("usage: greet [name...]\n", usage);
    const greeting = try prefix.runGreet(&.{"Zig"});
    defer gpa.free(greeting);
    try std.testing.expectEqualStrings("Hello, Zig!\n", greeting);
}
