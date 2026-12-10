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

    /// Prints the output of the command, so that a failing check shows what `zig` reported.
    fn show(output: Output) void {
        std.debug.print("\n--- zig output ({f}) ---\n{s}{s}--- end of zig output ---\n", .{ output.term, output.stdout, output.stderr });
    }

    fn expectContains(output: Output, needle: []const u8) !void {
        if (std.mem.find(u8, output.stderr, needle) == null) {
            output.show();
            std.debug.print("expected the output to contain: {s}\n", .{needle});
            return error.TestExpectedOutput;
        }
    }

    fn expectSuccess(output: Output) !void {
        if (!output.term.success()) {
            output.show();
            return error.TestCommandFailed;
        }
    }
};

fn zig(args: []const []const u8, cwd: std.process.Child.Cwd, environ_map: ?*const std.process.Environ.Map) !Output {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.append(gpa, task_env.zig_exe);
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{
        .argv = argv.items,
        .cwd = cwd,
        .environ_map = environ_map,
    });
    return .{ .term = result.term, .stdout = result.stdout, .stderr = result.stderr };
}

const required_tests = [_][]const u8{
    "duration.test_0",
    "duration.decltest.parse",
    "duration.decltest.format",
    "duration.test.parse rejects malformed input",
    "duration.test.round trip",
    "duration.Tokenizer.decltest.next",
    "duration.Tokenizer.test.splits amounts and units",
};

const slow_test = "duration.test.round trip of every minute in a week";

fn passed(comptime name: []const u8) []const u8 {
    return name ++ "...OK";
}

test "all tests pass and the slow test is skipped by default" {
    var environ_map = try std.testing.environ.createMap(gpa);
    defer environ_map.deinit();
    _ = environ_map.swapRemove("SLOW_TESTS");
    const output = try zig(&.{ "test", "src/duration.zig" }, .{ .path = project_dir }, &environ_map);
    defer output.deinit();
    try output.expectSuccess();
    inline for (required_tests) |name| try output.expectContains(passed(name));
    try output.expectContains(slow_test ++ "...SKIP");
    try output.expectContains("\n7 passed; 1 skipped; 0 failed.\n");
}

test "the slow test runs when SLOW_TESTS is set" {
    var environ_map = try std.testing.environ.createMap(gpa);
    defer environ_map.deinit();
    try environ_map.put("SLOW_TESTS", "1");
    const output = try zig(&.{ "test", "src/duration.zig" }, .{ .path = project_dir }, &environ_map);
    defer output.deinit();
    try output.expectSuccess();
    try output.expectContains(passed(slow_test));
    try output.expectContains("\nAll 8 tests passed.\n");
}

test "a filter selects the Tokenizer tests and the unnamed test" {
    const output = try zig(&.{ "test", "src/duration.zig", "--test-filter", "Tokenizer" }, .{ .path = project_dir }, null);
    defer output.deinit();
    try output.expectSuccess();
    try output.expectContains(passed("duration.test_0"));
    try output.expectContains(passed("duration.Tokenizer.decltest.next"));
    try output.expectContains(passed("duration.Tokenizer.test.splits amounts and units"));
    try output.expectContains("\nAll 3 tests passed.\n");
}

test "test_support works from another module in test builds" {
    const output = try zig(&.{
        "test",
        "--dep",
        "duration",
        "-Mroot=checks/support_check.zig",
        "-Mduration=src/duration.zig",
    }, .{ .path = project_dir }, null);
    defer output.deinit();
    try output.expectSuccess();
    try output.expectContains("\nAll 1 tests passed.\n");
}

test "test_support is empty outside of test builds" {
    const output = try zig(&.{
        "build-obj",
        "-fno-emit-bin",
        "--dep",
        "duration",
        "-Mroot=checks/release_check.zig",
        "-Mduration=src/duration.zig",
    }, .{ .path = project_dir }, null);
    defer output.deinit();
    try output.expectSuccess();
}

test "the tests fail when a minute has 61 seconds" {
    const original = "const seconds_per_minute = 60;";
    const source = try std.Io.Dir.cwd().readFileAlloc(io, project_dir ++ "/src/duration.zig", gpa, .unlimited);
    defer gpa.free(source);
    const index = std.mem.find(u8, source, original) orelse {
        std.debug.print("src/duration.zig must keep the line: {s}\n", .{original});
        return error.TestUnexpectedResult;
    };
    const mutant = try std.mem.concat(gpa, u8, &.{ source[0..index], "const seconds_per_minute = 61;", source[index + original.len ..] });
    defer gpa.free(mutant);

    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "duration.zig", .data = mutant });
    const output = try zig(&.{ "test", "duration.zig" }, .{ .dir = tmp.dir }, null);
    defer output.deinit();
    if (output.term.success()) {
        output.show();
        std.debug.print("the tests passed although a minute had 61 seconds\n", .{});
        return error.TestMutantSurvived;
    }
    try output.expectContains(" failed.\n");
}
