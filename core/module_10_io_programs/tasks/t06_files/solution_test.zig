const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

fn repeat(pattern: []const u8, times: usize) ![]u8 {
    const result = try gpa.alloc(u8, pattern.len * times);
    for (0..times) |i| @memcpy(result[i * pattern.len ..][0..pattern.len], pattern);
    return result;
}

fn expectFile(dir: std.Io.Dir, sub_path: []const u8, expected: []const u8) !void {
    const actual = try dir.readFileAlloc(io, sub_path, gpa, .unlimited);
    defer gpa.free(actual);
    try std.testing.expectEqualStrings(expected, actual);
}

test "writeText creates a file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try solution.writeText(io, tmp.dir, "hello.txt", "Hello, file!\n");
    try expectFile(tmp.dir, "hello.txt", "Hello, file!\n");
}

test "writeText truncates an existing file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "notes.txt", .data = "a much longer old text" });
    try solution.writeText(io, tmp.dir, "notes.txt", "new");
    try expectFile(tmp.dir, "notes.txt", "new");
}

test "writeText writes an empty file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try solution.writeText(io, tmp.dir, "empty.txt", "");
    try expectFile(tmp.dir, "empty.txt", "");
}

test "writeText fails in a missing directory" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try std.testing.expectError(error.FileNotFound, solution.writeText(io, tmp.dir, "missing/file.txt", "x"));
}

test "readText returns the file contents" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "data.txt", .data = "line 1\nline 2\n" });
    const text = try solution.readText(io, tmp.dir, "data.txt", gpa, 1024);
    defer gpa.free(text);
    try std.testing.expectEqualStrings("line 1\nline 2\n", text);
}

test "readText reads empty files and files of exactly max_bytes" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "empty.txt", .data = "" });
    try tmp.dir.writeFile(io, .{ .sub_path = "five.txt", .data = "12345" });
    const empty = try solution.readText(io, tmp.dir, "empty.txt", gpa, 0);
    defer gpa.free(empty);
    try std.testing.expectEqualStrings("", empty);
    const five = try solution.readText(io, tmp.dir, "five.txt", gpa, 5);
    defer gpa.free(five);
    try std.testing.expectEqualStrings("12345", five);
}

test "readText rejects files longer than max_bytes" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "six.txt", .data = "123456" });
    try std.testing.expectError(error.StreamTooLong, solution.readText(io, tmp.dir, "six.txt", gpa, 5));
}

test "readText fails for a missing file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try std.testing.expectError(error.FileNotFound, solution.readText(io, tmp.dir, "nope.txt", gpa, 1024));
}

test "appendLine creates a missing file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try solution.appendLine(io, tmp.dir, "log.txt", "first");
    try expectFile(tmp.dir, "log.txt", "first\n");
}

test "appendLine keeps existing contents" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "log.txt", .data = "start\n" });
    try solution.appendLine(io, tmp.dir, "log.txt", "second");
    try solution.appendLine(io, tmp.dir, "log.txt", "");
    try solution.appendLine(io, tmp.dir, "log.txt", "third");
    try expectFile(tmp.dir, "log.txt", "start\nsecond\n\nthird\n");
}

test "appendLine fails in a missing directory" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try std.testing.expectError(error.FileNotFound, solution.appendLine(io, tmp.dir, "missing/log.txt", "x"));
}

test "fileSize returns the size in bytes" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "a.txt", .data = "abcdef" });
    try tmp.dir.writeFile(io, .{ .sub_path = "empty.txt", .data = "" });
    try std.testing.expectEqual(@as(u64, 6), try solution.fileSize(io, tmp.dir, "a.txt"));
    try std.testing.expectEqual(@as(u64, 0), try solution.fileSize(io, tmp.dir, "empty.txt"));
}

test "fileSize fails for a missing file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try std.testing.expectError(error.FileNotFound, solution.fileSize(io, tmp.dir, "nope.txt"));
}

test "copyUppercase converts ASCII letters" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "in.txt", .data = "Hello, World! zig 0.17\n" });
    try solution.copyUppercase(io, tmp.dir, "in.txt", "out.txt");
    try expectFile(tmp.dir, "out.txt", "HELLO, WORLD! ZIG 0.17\n");
    try expectFile(tmp.dir, "in.txt", "Hello, World! zig 0.17\n");
}

test "copyUppercase streams large files" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const input = try repeat("abcdefghij", 10_000);
    defer gpa.free(input);
    const expected = try repeat("ABCDEFGHIJ", 10_000);
    defer gpa.free(expected);
    try tmp.dir.writeFile(io, .{ .sub_path = "big.txt", .data = input });
    try solution.copyUppercase(io, tmp.dir, "big.txt", "upper.txt");
    try expectFile(tmp.dir, "upper.txt", expected);
}

test "copyUppercase truncates the destination" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "in.txt", .data = "ok" });
    try tmp.dir.writeFile(io, .{ .sub_path = "out.txt", .data = "previous contents" });
    try solution.copyUppercase(io, tmp.dir, "in.txt", "out.txt");
    try expectFile(tmp.dir, "out.txt", "OK");
}

test "copyUppercase copies an empty file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "in.txt", .data = "" });
    try solution.copyUppercase(io, tmp.dir, "in.txt", "out.txt");
    try expectFile(tmp.dir, "out.txt", "");
}

test "copyUppercase fails for a missing source" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try std.testing.expectError(error.FileNotFound, solution.copyUppercase(io, tmp.dir, "nope.txt", "out.txt"));
}
