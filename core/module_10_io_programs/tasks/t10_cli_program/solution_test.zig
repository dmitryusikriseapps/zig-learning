const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

const Output = struct {
    stdout: std.Io.Writer.Allocating,
    stderr: std.Io.Writer.Allocating,
    code: u8,

    fn deinit(self: *Output) void {
        self.stdout.deinit();
        self.stderr.deinit();
    }
};

fn runWith(dir: std.Io.Dir, args: []const []const u8, input: []const u8) !Output {
    var output: Output = .{ .stdout = .init(gpa), .stderr = .init(gpa), .code = undefined };
    errdefer output.deinit();
    var stdin: std.Io.Reader = .fixed(input);
    output.code = try solution.run(io, dir, args, &stdin, &output.stdout.writer, &output.stderr.writer);
    return output;
}

test "run counts stdin" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{}, "hello world\nfoo  bar baz\n");
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 0), out.code);
    try std.testing.expectEqualStrings("2 5 25\n", out.stdout.written());
    try std.testing.expectEqualStrings("", out.stderr.written());
}

test "run counts empty stdin and input without newline" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var empty = try runWith(tmp.dir, &.{}, "");
    defer empty.deinit();
    try std.testing.expectEqualStrings("0 0 0\n", empty.stdout.written());
    var partial = try runWith(tmp.dir, &.{}, "\t one\r\ntwo");
    defer partial.deinit();
    try std.testing.expectEqualStrings("1 2 10\n", partial.stdout.written());
}

test "run selects columns" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var lines = try runWith(tmp.dir, &.{"-l"}, "a b\nc\n");
    defer lines.deinit();
    try std.testing.expectEqualStrings("2\n", lines.stdout.written());
    var words_bytes = try runWith(tmp.dir, &.{ "-c", "-w" }, "a b\nc\n");
    defer words_bytes.deinit();
    try std.testing.expectEqualStrings("3 6\n", words_bytes.stdout.written());
    var all = try runWith(tmp.dir, &.{ "-l", "-w", "-c", "-l" }, "a b\nc\n");
    defer all.deinit();
    try std.testing.expectEqualStrings("2 3 6\n", all.stdout.written());
}

test "run counts files and prints totals" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "a.txt", .data = "one two\nthree\n" });
    try tmp.dir.createDirPath(io, "sub");
    try tmp.dir.writeFile(io, .{ .sub_path = "sub/b.txt", .data = "four" });
    var out = try runWith(tmp.dir, &.{ "a.txt", "sub/b.txt" }, "ignored stdin");
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 0), out.code);
    try std.testing.expectEqualStrings("2 3 14 a.txt\n0 1 4 sub/b.txt\n2 4 18 total\n", out.stdout.written());
}

test "run prints no total for a single file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "a.txt", .data = "x y\n" });
    var out = try runWith(tmp.dir, &.{ "-w", "a.txt" }, "");
    defer out.deinit();
    try std.testing.expectEqualStrings("2 a.txt\n", out.stdout.written());
}

test "run streams large files" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const data = try gpa.alloc(u8, 100_000);
    defer gpa.free(data);
    for (data, 0..) |*byte, i| byte.* = "word word\n"[i % 10];
    try tmp.dir.writeFile(io, .{ .sub_path = "big.txt", .data = data });
    var out = try runWith(tmp.dir, &.{"big.txt"}, "");
    defer out.deinit();
    try std.testing.expectEqualStrings("10000 20000 100000 big.txt\n", out.stdout.written());
}

test "run reports missing files and continues" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "a.txt", .data = "a\n" });
    var out = try runWith(tmp.dir, &.{ "-l", "missing.txt", "a.txt" }, "");
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 1), out.code);
    try std.testing.expectEqualStrings("1 a.txt\n1 total\n", out.stdout.written());
    try std.testing.expectEqualStrings("wc: missing.txt: FileNotFound\n", out.stderr.written());
}

test "run reports stdin read failures" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var stdout: std.Io.Writer.Allocating = .init(gpa);
    defer stdout.deinit();
    var stderr: std.Io.Writer.Allocating = .init(gpa);
    defer stderr.deinit();
    var stdin: std.Io.Reader = .failing;
    const code = try solution.run(io, tmp.dir, &.{}, &stdin, &stdout.writer, &stderr.writer);
    try std.testing.expectEqual(@as(u8, 1), code);
    try std.testing.expectEqualStrings("", stdout.written());
    try std.testing.expectEqualStrings("wc: stdin: ReadFailed\n", stderr.written());
}

test "run rejects unknown options" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "-l", "-x", "--help" }, "a\n");
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 2), out.code);
    try std.testing.expectEqualStrings("", out.stdout.written());
    try std.testing.expectEqualStrings("wc: unknown option '-x'\n", out.stderr.written());
}

test "run prints usage for --help" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var out = try runWith(tmp.dir, &.{ "a.txt", "--help", "-x" }, "");
    defer out.deinit();
    try std.testing.expectEqual(@as(u8, 0), out.code);
    try std.testing.expectEqualStrings("usage: wc [-l] [-w] [-c] [file...]\n", out.stdout.written());
    try std.testing.expectEqualStrings("", out.stderr.written());
}

test "run flushes buffered writers" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var stdout: std.Io.Writer.Allocating = .init(gpa);
    defer stdout.deinit();
    var stdout_buffer: [4]u8 = undefined;
    var stdout_indirect: std.testing.WriterIndirect = .init(&stdout.writer, &stdout_buffer);
    var stderr: std.Io.Writer.Allocating = .init(gpa);
    defer stderr.deinit();
    var stderr_buffer: [4]u8 = undefined;
    var stderr_indirect: std.testing.WriterIndirect = .init(&stderr.writer, &stderr_buffer);
    var stdin: std.Io.Reader = .fixed("a b c\n");
    const failed = try solution.run(io, tmp.dir, &.{"-x"}, &stdin, &stdout_indirect.interface, &stderr_indirect.interface);
    try std.testing.expectEqual(@as(u8, 2), failed);
    try std.testing.expectEqualStrings("wc: unknown option '-x'\n", stderr.written());
    const succeeded = try solution.run(io, tmp.dir, &.{}, &stdin, &stdout_indirect.interface, &stderr_indirect.interface);
    try std.testing.expectEqual(@as(u8, 0), succeeded);
    try std.testing.expectEqualStrings("1 3 6\n", stdout.written());
}

test "run fails when stdout fails" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    var stderr: std.Io.Writer.Allocating = .init(gpa);
    defer stderr.deinit();
    var stdout: std.Io.Writer = .failing;
    var stdin: std.Io.Reader = .fixed("a\n");
    try std.testing.expectError(error.WriteFailed, solution.run(io, tmp.dir, &.{}, &stdin, &stdout, &stderr.writer));
}
