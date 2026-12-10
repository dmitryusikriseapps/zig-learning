const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;
const project_dir = task_env.task_dir ++ "/project";

const Output = struct {
    stdout: []u8,
    stderr: []u8,
    success: bool,

    fn deinit(self: Output) void {
        gpa.free(self.stdout);
        gpa.free(self.stderr);
    }
};

/// Runs `zig build <args>` in `project/`, whatever its exit code.
fn zigBuildAny(args: []const []const u8) !Output {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build" });
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{ .argv = argv.items, .cwd = .{ .path = project_dir } });
    return .{
        .stdout = result.stdout,
        .stderr = result.stderr,
        .success = switch (result.term) {
            .exited => |code| code == 0,
            else => false,
        },
    };
}

/// Runs `zig build <args>` in `project/` and returns its standard output, which the caller frees.
/// Fails, showing the standard error of the build, when it does not exit with code 0.
fn zigBuild(args: []const []const u8) ![]u8 {
    const out = try zigBuildAny(args);
    defer gpa.free(out.stderr);
    errdefer gpa.free(out.stdout);
    if (!out.success) {
        std.debug.print("zig build failed:\n{s}\n", .{out.stderr});
        return error.BuildFailed;
    }
    return out.stdout;
}

/// Runs `zig build <args>` in `project/` and expects it to fail with `message` in its standard error.
fn expectBuildFailure(args: []const []const u8, message: []const u8) !void {
    const out = try zigBuildAny(args);
    defer out.deinit();
    try std.testing.expect(!out.success);
    if (std.mem.find(u8, out.stderr, message) == null) {
        std.debug.print("'{s}' is missing in:\n{s}\n", .{ message, out.stderr });
        return error.MissingMessage;
    }
}

/// Expects the line of `flag` in `help` to end with `description`, and returns the text after it.
fn expectOption(help: []const u8, flag: []const u8, description: []const u8) ![]const u8 {
    var lines = std.mem.splitScalar(u8, help, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, " ");
        if (!std.mem.startsWith(u8, trimmed, flag)) continue;
        try std.testing.expectEqualStrings(description, std.mem.trim(u8, trimmed[flag.len..], " "));
        return lines.rest();
    }
    std.debug.print("option '{s}' is missing in:\n{s}\n", .{ flag, help });
    return error.MissingOption;
}

/// Expects `actual` to be `count` copies of `text`.
fn expectRepeated(text: []const u8, count: usize, actual: []const u8) !void {
    const expected = try gpa.alloc(u8, text.len * count);
    defer gpa.free(expected);
    for (0..count) |i| @memcpy(expected[i * text.len ..][0..text.len], text);
    try std.testing.expectEqualStrings(expected, actual);
}

test "the help lists the options with their types and descriptions" {
    const help = try zigBuild(&.{"--help"});
    defer gpa.free(help);
    _ = try expectOption(help, "-Dtarget=[string]", "The CPU architecture, OS, and ABI to build for");
    _ = try expectOption(help, "-Dgreeting=[string]", "Greeting word");
    _ = try expectOption(help, "-Drepeat=[int]", "How many times to print the banner (1-9)");
    _ = try expectOption(help, "-Dshout=[bool]", "Print the banner in upper case");
    const after_style = try expectOption(help, "-Dstyle=[enum]", "Banner style");
    var lines = std.mem.splitScalar(u8, after_style, '\n');
    for ([_][]const u8{ "Supported Values:", "plain", "box", "underline" }) |expected| {
        try std.testing.expectEqualStrings(expected, std.mem.trim(u8, lines.next() orelse "", " "));
    }
}

test "run uses the defaults without options" {
    const out = try zigBuild(&.{"run"});
    defer gpa.free(out);
    try std.testing.expectEqualStrings("Hello, world!\n", out);
}

test "run reads every option" {
    const box = try zigBuild(&.{ "run", "-Dgreeting=Hi", "-Drepeat=2", "-Dshout", "-Dstyle=box", "--", "Zig" });
    defer gpa.free(box);
    try expectRepeated("+----------+\n| HI, ZIG! |\n+----------+\n", 2, box);

    const underline = try zigBuild(&.{ "run", "-Dgreeting=Good morning", "-Dshout=false", "-Dstyle=underline", "--", "Ann" });
    defer gpa.free(underline);
    try std.testing.expectEqualStrings("Good morning, Ann!\n==================\n", underline);

    const plain = try zigBuild(&.{ "run", "-Drepeat=9", "-Dstyle=plain", "-Dshout=true" });
    defer gpa.free(plain);
    try expectRepeated("HELLO, WORLD!\n", 9, plain);
}

test "repeat outside 1-9 fails the build" {
    try expectBuildFailure(&.{"-Drepeat=0"}, "-Drepeat must be between 1 and 9");
    try expectBuildFailure(&.{ "run", "-Drepeat=10" }, "-Drepeat must be between 1 and 9");
}

test "invalid option values are rejected" {
    try expectBuildFailure(&.{"-Drepeat=300"}, "cannot fit into type u8");
    try expectBuildFailure(&.{"-Dstyle=fancy"}, "expected -Dstyle to be of type");
    try expectBuildFailure(&.{"-Dshout=maybe"}, "expected -Dshout to be a boolean");
}
