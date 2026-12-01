const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

const usage = "usage: zcheck <list|run> [--fail-fast] [--quiet] [--verbose] [--color <auto|always|never>] <file>\n";

const checks = "# smoke checks\n" ++
    "true\n" ++
    "  test -f data.txt  \n" ++
    "exit 3\n" ++
    "\n" ++
    "\techo oops >&2; echo second >&2; exit 1\n" ++
    "echo ignored";

const Output = struct {
    stdout: std.Io.Writer.Allocating,
    stderr: std.Io.Writer.Allocating,
    code: u8,

    fn deinit(self: *Output) void {
        self.stdout.deinit();
        self.stderr.deinit();
    }
};

fn setup() !std.testing.TmpDir {
    var tmp = std.testing.tmpDir(.{});
    errdefer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "checks.txt", .data = checks });
    try tmp.dir.writeFile(io, .{ .sub_path = "data.txt", .data = "" });
    try tmp.dir.writeFile(io, .{ .sub_path = "good.txt", .data = "true\r\n# done\r\n" });
    try tmp.dir.writeFile(io, .{ .sub_path = "empty.txt", .data = "\n  \n# nothing\n" });
    return tmp;
}

fn runWith(dir: std.Io.Dir, args: []const []const u8, mode: std.Io.Terminal.Mode) !Output {
    var output: Output = .{ .stdout = .init(gpa), .stderr = .init(gpa), .code = undefined };
    errdefer output.deinit();
    const stdout: std.Io.Terminal = .{ .writer = &output.stdout.writer, .mode = mode };
    output.code = try solution.run(gpa, io, dir, args, stdout, &output.stderr.writer);
    return output;
}

test "list numbers the checks" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "list", "checks.txt" }, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 0), out.code);
    try std.testing.expectEqualStrings(
        "1. true\n2. test -f data.txt\n3. exit 3\n4. echo oops >&2; echo second >&2; exit 1\n5. echo ignored\n",
        out.stdout.written(),
    );
    try std.testing.expectEqualStrings("", out.stderr.written());
}

test "run reports every check and a summary" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "run", "checks.txt" }, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 1), out.code);
    try std.testing.expectEqualStrings(
        "[PASS] true\n" ++
            "[PASS] test -f data.txt\n" ++
            "[FAIL] exit 3 (exited with code 3)\n" ++
            "[FAIL] echo oops >&2; echo second >&2; exit 1 (exited with code 1)\n" ++
            "[PASS] echo ignored\n" ++
            "3 passed, 2 failed\n",
        out.stdout.written(),
    );
    try std.testing.expectEqualStrings("", out.stderr.written());
}

test "run uses colors from the terminal mode" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "run", "good.txt" }, .escape_codes);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 0), out.code);
    try std.testing.expectEqualStrings(
        "[\x1b[1m\x1b[32mPASS\x1b[0m] true\n\x1b[32m1 passed, 0 failed\x1b[0m\n",
        out.stdout.written(),
    );
}

test "run follows the color flag" {
    var tmp = try setup();
    defer tmp.cleanup();
    var never = try runWith(tmp.dir, &.{ "run", "--color=never", "good.txt" }, .escape_codes);
    defer never.deinit();
    try std.testing.expectEqualStrings("[PASS] true\n1 passed, 0 failed\n", never.stdout.written());
    var always = try runWith(tmp.dir, &.{ "run", "--quiet", "--color", "always", "checks.txt", "--fail-fast" }, .no_color);
    defer always.deinit();
    try std.testing.expectEqual(@as(u8, 1), always.code);
    try std.testing.expectEqualStrings(
        "[\x1b[1m\x1b[31mFAIL\x1b[0m] exit 3 (exited with code 3)\n\x1b[31m2 passed, 1 failed\x1b[0m\n",
        always.stdout.written(),
    );
}

test "run stops at the first failure with fail-fast" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "run", "checks.txt", "--fail-fast" }, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 1), out.code);
    try std.testing.expectEqualStrings(
        "[PASS] true\n[PASS] test -f data.txt\n[FAIL] exit 3 (exited with code 3)\n2 passed, 1 failed\n",
        out.stdout.written(),
    );
}

test "run logs with verbose" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "run", "--verbose", "--quiet", "--no-quiet", "--quiet", "checks.txt" }, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 1), out.code);
    try std.testing.expectEqualStrings(
        "[FAIL] exit 3 (exited with code 3)\n" ++
            "[FAIL] echo oops >&2; echo second >&2; exit 1 (exited with code 1)\n" ++
            "3 passed, 2 failed\n",
        out.stdout.written(),
    );
    try std.testing.expectEqualStrings(
        "info(zcheck): running 'true'\n" ++
            "info(zcheck): running 'test -f data.txt'\n" ++
            "info(zcheck): running 'exit 3'\n" ++
            "info(zcheck): running 'echo oops >&2; echo second >&2; exit 1'\n" ++
            "warning(zcheck): oops\n" ++
            "info(zcheck): running 'echo ignored'\n",
        out.stderr.written(),
    );
}

test "run succeeds without checks" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "run", "empty.txt" }, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 0), out.code);
    try std.testing.expectEqualStrings("0 passed, 0 failed\n", out.stdout.written());
    var listed = try runWith(tmp.dir, &.{ "list", "empty.txt" }, .no_color);
    defer listed.deinit();
    try std.testing.expectEqualStrings("", listed.stdout.written());
}

test "run reports unreadable files" {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "run", "missing.txt" }, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 2), out.code);
    try std.testing.expectEqualStrings("", out.stdout.written());
    try std.testing.expectEqualStrings("zcheck: missing.txt: FileNotFound\n", out.stderr.written());
}

fn expectUsageError(args: []const []const u8, message: []const u8) !void {
    var tmp = try setup();
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, args, .no_color);
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 2), out.code);
    try std.testing.expectEqualStrings("", out.stdout.written());
    const expected = try std.mem.concat(gpa, u8, &.{ "zcheck: ", message, "\n", usage });
    defer gpa.free(expected);
    try std.testing.expectEqualStrings(expected, out.stderr.written());
}

test "run reports missing and unknown commands" {
    try expectUsageError(&.{}, "missing command");
    try expectUsageError(&.{"check"}, "unknown command 'check'");
    try expectUsageError(&.{ "--verbose", "run", "checks.txt" }, "unknown command '--verbose'");
}

test "run reports invalid flags" {
    try expectUsageError(&.{ "run", "--fast", "checks.txt" }, "unknown flag '--fast'");
    try expectUsageError(&.{ "run", "--no-color", "checks.txt" }, "unknown flag '--no-color'");
    try expectUsageError(&.{ "list", "checks.txt", "--color" }, "missing value for '--color'");
    try expectUsageError(&.{ "list", "--color=sometimes", "checks.txt" }, "invalid value for '--color=sometimes'");
    try expectUsageError(&.{ "list", "--color", "yes", "checks.txt" }, "invalid value for '--color'");
    try expectUsageError(&.{ "run", "--quiet=true", "checks.txt" }, "invalid value for '--quiet=true'");
}

test "run reports missing and extra files" {
    try expectUsageError(&.{"run"}, "missing file");
    try expectUsageError(&.{ "list", "--verbose" }, "missing file");
    try expectUsageError(&.{ "run", "a.txt", "b.txt", "--bad" }, "unexpected argument 'b.txt'");
    try expectUsageError(&.{ "run", "--bad", "a.txt", "b.txt" }, "unknown flag '--bad'");
}

test "run fails when stdout fails" {
    var tmp = try setup();
    defer tmp.cleanup();
    var buffer: [8]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    var stderr: std.Io.Writer.Allocating = .init(gpa);
    defer stderr.deinit();
    const stdout: std.Io.Terminal = .{ .writer = &w, .mode = .no_color };
    try std.testing.expectError(error.WriteFailed, solution.run(gpa, io, tmp.dir, &.{ "list", "checks.txt" }, stdout, &stderr.writer));
}
