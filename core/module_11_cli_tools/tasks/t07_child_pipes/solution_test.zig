const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

test "pipeThrough feeds input and collects output" {
    const output = try solution.pipeThrough(gpa, io, &.{ "/bin/sh", "-c", "while IFS= read -r line; do echo \"> $line\"; done" }, "first\nsecond line\n");
    defer gpa.free(output);
    try std.testing.expectEqualStrings("> first\n> second line\n", output);
}

test "pipeThrough closes the input so the child can finish" {
    const output = try solution.pipeThrough(gpa, io, &.{ "/bin/sh", "-c", "cat; echo done" }, "no newline");
    defer gpa.free(output);
    try std.testing.expectEqualStrings("no newlinedone\n", output);
}

test "pipeThrough handles empty input and larger input" {
    const empty = try solution.pipeThrough(gpa, io, &.{ "/bin/sh", "-c", "cat" }, "");
    defer gpa.free(empty);
    try std.testing.expectEqualStrings("", empty);

    var input: [3000]u8 = undefined;
    for (&input, 0..) |*byte, i| byte.* = if (i % 60 == 59) '\n' else 'a' + @as(u8, @intCast(i % 26));
    const copy = try solution.pipeThrough(gpa, io, &.{ "/bin/sh", "-c", "cat" }, &input);
    defer gpa.free(copy);
    try std.testing.expectEqualStrings(&input, copy);
}

test "pipeThrough reports failing commands" {
    try std.testing.expectError(error.CommandFailed, solution.pipeThrough(gpa, io, &.{ "/bin/sh", "-c", "cat; exit 2" }, "data\n"));
    try std.testing.expectError(error.FileNotFound, solution.pipeThrough(gpa, io, &.{"/nonexistent/zig-learning-tool"}, "data\n"));
}

test "countLines streams large output" {
    const script = "i=0; while [ $i -lt 20000 ]; do echo \"line $i\"; i=$((i+1)); done";
    try std.testing.expectEqual(@as(u64, 20_000), try solution.countLines(io, &.{ "/bin/sh", "-c", script }));
}

test "countLines counts newline bytes" {
    try std.testing.expectEqual(@as(u64, 0), try solution.countLines(io, &.{ "/bin/sh", "-c", "true" }));
    try std.testing.expectEqual(@as(u64, 1), try solution.countLines(io, &.{ "/bin/sh", "-c", "printf 'a\\nb'" }));
    try std.testing.expectEqual(@as(u64, 3), try solution.countLines(io, &.{ "/bin/sh", "-c", "printf '\\n\\n\\n'" }));
}

test "countLines reports failing commands" {
    try std.testing.expectError(error.CommandFailed, solution.countLines(io, &.{ "/bin/sh", "-c", "echo one; exit 1" }));
    try std.testing.expectError(error.FileNotFound, solution.countLines(io, &.{"/nonexistent/zig-learning-tool"}));
}

test "runIn uses the directory and the environment" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "name.txt", .data = "zig\n" });
    var env: std.process.Environ.Map = .init(gpa);
    defer env.deinit();
    try env.put("GREETING", "hello");
    const output = try solution.runIn(gpa, io, tmp.dir, &env, "read name < name.txt; echo \"$GREETING $name ${HOME-unset}\"");
    defer gpa.free(output);
    try std.testing.expectEqualStrings("hello zig unset\n", output);
}

test "runIn starts with an empty environment" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var env: std.process.Environ.Map = .init(gpa);
    defer env.deinit();
    const output = try solution.runIn(gpa, io, tmp.dir, &env, "echo \"${HOME-none} ${USER-none} ${GREETING-none}\"");
    defer gpa.free(output);
    try std.testing.expectEqualStrings("none none none\n", output);
}

test "runIn reports failing scripts" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var env: std.process.Environ.Map = .init(gpa);
    defer env.deinit();
    try std.testing.expectError(error.CommandFailed, solution.runIn(gpa, io, tmp.dir, &env, "read line < missing.txt"));
}
