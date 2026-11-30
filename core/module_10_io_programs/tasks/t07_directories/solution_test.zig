const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

fn writeFiles(dir: std.Io.Dir) !void {
    try dir.createDirPath(io, "src/deep");
    try dir.createDirPath(io, "docs.txt");
    try dir.writeFile(io, .{ .sub_path = "a.txt", .data = "12345" });
    try dir.writeFile(io, .{ .sub_path = "b.md", .data = "123" });
    try dir.writeFile(io, .{ .sub_path = "notes.txt.bak", .data = "1" });
    try dir.writeFile(io, .{ .sub_path = "src/c.txt", .data = "1234567890" });
    try dir.writeFile(io, .{ .sub_path = "src/e.TXT", .data = "12" });
    try dir.writeFile(io, .{ .sub_path = "src/deep/d.txt", .data = "" });
    try dir.writeFile(io, .{ .sub_path = "src/deep/f.md", .data = "1234" });
}

fn expectDir(dir: std.Io.Dir, sub_path: []const u8) !void {
    var opened = try dir.openDir(io, sub_path, .{});
    opened.close(io);
}

test "createLayout creates nested directories" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try solution.createLayout(io, tmp.dir, &.{ "a/b/c", "a/d", "e" });
    try expectDir(tmp.dir, "a/b/c");
    try expectDir(tmp.dir, "a/d");
    try expectDir(tmp.dir, "e");
}

test "createLayout accepts existing directories and no paths" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try solution.createLayout(io, tmp.dir, &.{ "x/y", "x/y", "x" });
    try solution.createLayout(io, tmp.dir, &.{});
    try expectDir(tmp.dir, "x/y");
}

test "createLayout fails through a file" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "file", .data = "x" });
    try std.testing.expectError(error.NotDir, solution.createLayout(io, tmp.dir, &.{"file/sub"}));
}

test "countEntries counts direct children only" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    try writeFiles(tmp.dir);
    const counts = try solution.countEntries(io, tmp.dir);
    try std.testing.expectEqual(@as(usize, 3), counts.files);
    try std.testing.expectEqual(@as(usize, 2), counts.directories);
}

test "countEntries of an empty directory is zero" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    const counts = try solution.countEntries(io, tmp.dir);
    try std.testing.expectEqual(@as(usize, 0), counts.files);
    try std.testing.expectEqual(@as(usize, 0), counts.directories);
}

test "countByExtension counts files at every depth" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    try writeFiles(tmp.dir);
    try std.testing.expectEqual(@as(usize, 3), try solution.countByExtension(io, tmp.dir, gpa, ".txt"));
    try std.testing.expectEqual(@as(usize, 2), try solution.countByExtension(io, tmp.dir, gpa, ".md"));
    try std.testing.expectEqual(@as(usize, 1), try solution.countByExtension(io, tmp.dir, gpa, ".TXT"));
    try std.testing.expectEqual(@as(usize, 1), try solution.countByExtension(io, tmp.dir, gpa, ".bak"));
}

test "countByExtension returns zero without matches" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    try writeFiles(tmp.dir);
    try std.testing.expectEqual(@as(usize, 0), try solution.countByExtension(io, tmp.dir, gpa, ".zig"));
    var empty = std.testing.tmpDir(.{ .iterate = true });
    defer empty.cleanup();
    try std.testing.expectEqual(@as(usize, 0), try solution.countByExtension(io, empty.dir, gpa, ".txt"));
}

test "countByExtension rejects invalid extensions" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    try std.testing.expectError(error.InvalidExtension, solution.countByExtension(io, tmp.dir, gpa, "txt"));
    try std.testing.expectError(error.InvalidExtension, solution.countByExtension(io, tmp.dir, gpa, "."));
    try std.testing.expectError(error.InvalidExtension, solution.countByExtension(io, tmp.dir, gpa, ""));
}

test "totalSize sums file sizes at every depth" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    try writeFiles(tmp.dir);
    try std.testing.expectEqual(@as(u64, 25), try solution.totalSize(io, tmp.dir, gpa));
}

test "totalSize of directories without files is zero" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    try tmp.dir.createDirPath(io, "a/b/c");
    try std.testing.expectEqual(@as(u64, 0), try solution.totalSize(io, tmp.dir, gpa));
}
