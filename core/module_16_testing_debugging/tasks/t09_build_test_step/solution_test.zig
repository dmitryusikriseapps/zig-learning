const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;

const project_dir = task_env.task_dir ++ "/project";

const Output = struct {
    term: std.process.Child.Term,
    stdout: []u8,
    stderr: []u8,

    fn deinit(output: Output) void {
        gpa.free(output.stdout);
        gpa.free(output.stderr);
    }

    /// Prints the output of the command, so that a failing check shows what `zig build` reported.
    fn show(output: Output) void {
        std.debug.print("\n--- zig build output ({f}) ---\n{s}{s}--- end of zig build output ---\n", .{ output.term, output.stdout, output.stderr });
    }

    fn expectSuccess(output: Output) !void {
        if (!output.term.success()) {
            output.show();
            return error.TestCommandFailed;
        }
    }

    fn expectContains(output: Output, needle: []const u8) !void {
        if (std.mem.find(u8, output.stderr, needle) == null) {
            output.show();
            std.debug.print("expected the output to contain: {s}\n", .{needle});
            return error.TestExpectedOutput;
        }
    }
};

/// Runs `zig build` in the project with a fresh cache, so that every test step really runs.
fn zigBuild(cache_dir: []const u8, args: []const []const u8) !Output {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build", "--cache-dir", cache_dir });
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{ .argv = argv.items, .cwd = .{ .path = project_dir } });
    return .{ .term = result.term, .stdout = result.stdout, .stderr = result.stderr };
}

test "zig build test runs the configured test steps" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const cache_dir = try tmp.dir.realPathFileAlloc(io, ".", gpa);
    defer gpa.free(cache_dir);

    {
        // Both test artifacts run, the slow test skips itself.
        const output = try zigBuild(cache_dir, &.{ "test", "--summary", "all" });
        defer output.deinit();
        try output.expectSuccess();
        try output.expectContains("run test lib 5 pass, 1 skip (6 total)");
        try output.expectContains("run test exe 2 pass (2 total)");
        try output.expectContains("; 7/8 tests passed (1 skipped)\n");
    }
    {
        // -Dslow-tests runs the slow test.
        const output = try zigBuild(cache_dir, &.{ "test", "--summary", "all", "-Dslow-tests" });
        defer output.deinit();
        try output.expectSuccess();
        try output.expectContains("run test lib 6 pass (6 total)");
        try output.expectContains("; 8/8 tests passed\n");
    }
    {
        // -Dtest-filter reaches both test artifacts.
        const output = try zigBuild(cache_dir, &.{ "test", "--summary", "all", "-Dtest-filter=fixtures" });
        defer output.deinit();
        try output.expectSuccess();
        try output.expectContains("run test lib 1 pass (1 total)");
        try output.expectContains("run test exe 1 pass (1 total)");
        try output.expectContains("; 2/2 tests passed\n");
    }
    {
        // -Dtest-filter can be repeated.
        const output = try zigBuild(cache_dir, &.{ "test", "--summary", "all", "-Dtest-filter=isSlug", "-Dtest-filter=joinArgs" });
        defer output.deinit();
        try output.expectSuccess();
        try output.expectContains("run test lib 1 pass (1 total)");
        try output.expectContains("run test exe 2 pass (2 total)");
        try output.expectContains("; 3/3 tests passed\n");
    }
    {
        // The program still works.
        const output = try zigBuild(cache_dir, &.{ "run", "--", "Hello,", "World!" });
        defer output.deinit();
        try output.expectSuccess();
        try std.testing.expectEqualStrings("hello-world\n", output.stdout);
    }
}
