const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

test "shell captures output and exit code" {
    const result = try solution.shell(gpa, io, "echo out; echo err >&2; exit 3");
    defer gpa.free(result.stdout);
    defer gpa.free(result.stderr);
    try std.testing.expectEqualStrings("out\n", result.stdout);
    try std.testing.expectEqualStrings("err\n", result.stderr);
    try std.testing.expect(result.term == .exited);
    try std.testing.expectEqual(@as(u8, 3), result.term.exited);
}

test "shell does not read the parent's standard input" {
    const result = try solution.shell(gpa, io, "if read line; then echo got; else echo none; fi");
    defer gpa.free(result.stdout);
    defer gpa.free(result.stderr);
    try std.testing.expectEqualStrings("none\n", result.stdout);
    try std.testing.expect(result.term.success());
}

test "shell passes the script as one argument" {
    const result = try solution.shell(gpa, io, "printf '%s|' \"a b\" c");
    defer gpa.free(result.stdout);
    defer gpa.free(result.stderr);
    try std.testing.expectEqualStrings("a b|c|", result.stdout);
}

test "shellLine trims trailing line breaks" {
    const line = try solution.shellLine(gpa, io, "printf 'hello world\\r\\n\\n\\n'");
    defer gpa.free(line);
    try std.testing.expectEqualStrings("hello world", line);
    const inner = try solution.shellLine(gpa, io, "printf 'a\\n\\nb\\n'");
    defer gpa.free(inner);
    try std.testing.expectEqualStrings("a\n\nb", inner);
}

test "shellLine returns empty output" {
    const line = try solution.shellLine(gpa, io, "true");
    defer gpa.free(line);
    try std.testing.expectEqualStrings("", line);
}

test "shellLine reports failing scripts" {
    try std.testing.expectError(error.CommandFailed, solution.shellLine(gpa, io, "echo partial; exit 1"));
    try std.testing.expectError(error.CommandFailed, solution.shellLine(gpa, io, "kill -TERM $$"));
}

test "exitCode returns exit codes" {
    try std.testing.expectEqual(@as(?u8, 0), try solution.exitCode(gpa, io, &.{ "/bin/sh", "-c", "echo ignored" }));
    try std.testing.expectEqual(@as(?u8, 42), try solution.exitCode(gpa, io, &.{ "/bin/sh", "-c", "exit 42" }));
    try std.testing.expectEqual(@as(?u8, 255), try solution.exitCode(gpa, io, &.{ "/bin/sh", "-c", "exit 255" }));
}

test "exitCode returns null for signals" {
    try std.testing.expectEqual(@as(?u8, null), try solution.exitCode(gpa, io, &.{ "/bin/sh", "-c", "kill -KILL $$" }));
}

test "exitCode reports programs that cannot start" {
    try std.testing.expectError(error.FileNotFound, solution.exitCode(gpa, io, &.{"/nonexistent/zig-learning-tool"}));
}

test "captureLimited returns output up to the limit" {
    const script = "i=0; while [ $i -lt 1000 ]; do printf '0123456789'; i=$((i+1)); done";
    const output = try solution.captureLimited(gpa, io, &.{ "/bin/sh", "-c", script }, 10_000);
    defer gpa.free(output);
    try std.testing.expectEqual(@as(usize, 10_000), output.len);
    try std.testing.expectEqualStrings("0123456789", output[9_990..]);
}

test "captureLimited rejects longer output" {
    const script = "i=0; while [ $i -lt 1000 ]; do printf '0123456789'; i=$((i+1)); done";
    try std.testing.expectError(error.StreamTooLong, solution.captureLimited(gpa, io, &.{ "/bin/sh", "-c", script }, 9_999));
    try std.testing.expectError(error.StreamTooLong, solution.captureLimited(gpa, io, &.{ "/bin/sh", "-c", "echo x" }, 0));
}

test "captureLimited reports programs that cannot start" {
    try std.testing.expectError(error.FileNotFound, solution.captureLimited(gpa, io, &.{"/nonexistent/zig-learning-tool"}, 10));
}
