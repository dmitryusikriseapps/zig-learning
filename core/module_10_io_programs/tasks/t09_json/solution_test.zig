const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "parseTasks parses every field" {
    const parsed = try solution.parseTasks(gpa,
        \\[{"id": 1, "title": "Write docs", "done": true, "tags": ["docs", "zig"]},
        \\ {"id": 2, "title": "Ship"}]
    );
    defer parsed.deinit();
    const tasks = parsed.value;
    try std.testing.expectEqual(@as(usize, 2), tasks.len);
    try std.testing.expectEqual(@as(u32, 1), tasks[0].id);
    try std.testing.expectEqualStrings("Write docs", tasks[0].title);
    try std.testing.expect(tasks[0].done);
    try std.testing.expectEqual(@as(usize, 2), tasks[0].tags.len);
    try std.testing.expectEqualStrings("zig", tasks[0].tags[1]);
    try std.testing.expectEqual(@as(u32, 2), tasks[1].id);
    try std.testing.expect(!tasks[1].done);
    try std.testing.expectEqual(@as(usize, 0), tasks[1].tags.len);
}

test "parseTasks ignores unknown fields and decodes escapes" {
    const parsed = try solution.parseTasks(gpa,
        \\[{"id": 3, "title": "Say \"hi\"\n", "priority": "high"}]
    );
    defer parsed.deinit();
    try std.testing.expectEqualStrings("Say \"hi\"\n", parsed.value[0].title);
}

test "parseTasks parses an empty array" {
    const parsed = try solution.parseTasks(gpa, "[]");
    defer parsed.deinit();
    try std.testing.expectEqual(@as(usize, 0), parsed.value.len);
}

test "parseTasks rejects malformed JSON" {
    try std.testing.expectError(error.SyntaxError, solution.parseTasks(gpa, "[{\"id\": 1,]"));
    try std.testing.expectError(error.UnexpectedEndOfInput, solution.parseTasks(gpa, "[{\"id\": 1"));
}

test "parseTasks rejects missing required fields" {
    try std.testing.expectError(error.MissingField, solution.parseTasks(gpa, "[{\"id\": 1}]"));
    try std.testing.expectError(error.MissingField, solution.parseTasks(gpa, "[{\"title\": \"x\"}]"));
}

test "parseTasks rejects values of the wrong type" {
    try std.testing.expectError(error.UnexpectedToken, solution.parseTasks(gpa, "[{\"id\": 1, \"title\": 5}]"));
    try std.testing.expectError(error.UnexpectedToken, solution.parseTasks(gpa, "{\"id\": 1}"));
}

test "parseTasks rejects ids outside u32" {
    try std.testing.expectError(error.Overflow, solution.parseTasks(gpa, "[{\"id\": 4294967296, \"title\": \"x\"}]"));
}

test "parseTasks rejects duplicate fields" {
    try std.testing.expectError(error.DuplicateField, solution.parseTasks(gpa, "[{\"id\": 1, \"id\": 2, \"title\": \"x\"}]"));
}

test "writeTask writes minified JSON" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writeTask(&aw.writer, .{ .id = 1, .title = "Write \"docs\"", .done = true, .tags = &.{ "a", "b" } });
    try std.testing.expectEqualStrings(
        \\{"id":1,"title":"Write \"docs\"","done":true,"tags":["a","b"]}
    , aw.written());
}

test "writeTask writes default fields" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writeTask(&aw.writer, .{ .id = 0, .title = "" });
    try std.testing.expectEqualStrings(
        \\{"id":0,"title":"","done":false,"tags":[]}
    , aw.written());
}

test "writeTask fails when the writer is full" {
    var buffer: [10]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeTask(&w, .{ .id = 1, .title = "long title" }));
}

test "writePending keeps only pending tasks" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writePending(gpa,
        \\[{"id": 1, "title": "a", "done": true},
        \\ {"id": 2, "title": "b", "tags": ["x"]},
        \\ {"id": 3, "title": "c", "done": false}]
    , &aw.writer);
    try std.testing.expectEqualStrings(
        \\[
        \\  {
        \\    "id": 2,
        \\    "title": "b",
        \\    "done": false,
        \\    "tags": [
        \\      "x"
        \\    ]
        \\  },
        \\  {
        \\    "id": 3,
        \\    "title": "c",
        \\    "done": false,
        \\    "tags": []
        \\  }
        \\]
    , aw.written());
}

test "writePending writes an empty array when everything is done" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writePending(gpa, "[{\"id\": 1, \"title\": \"a\", \"done\": true}]", &aw.writer);
    try std.testing.expectEqualStrings("[]", aw.written());
}

test "writePending reports parse and write errors" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try std.testing.expectError(error.SyntaxError, solution.writePending(gpa, "[}", &aw.writer));
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writePending(gpa, "[{\"id\": 1, \"title\": \"a\"}]", &w));
}

test "readIntegerField reads top-level integers" {
    const text = "{\"version\": 3, \"offset\": -12, \"name\": \"x\"}";
    try std.testing.expectEqual(@as(?i64, 3), try solution.readIntegerField(gpa, text, "version"));
    try std.testing.expectEqual(@as(?i64, -12), try solution.readIntegerField(gpa, text, "offset"));
}

test "readIntegerField returns null for missing fields" {
    try std.testing.expectEqual(@as(?i64, null), try solution.readIntegerField(gpa, "{\"a\": {\"b\": 1}}", "b"));
    try std.testing.expectEqual(@as(?i64, null), try solution.readIntegerField(gpa, "{}", "a"));
}

test "readIntegerField rejects documents that are not objects" {
    try std.testing.expectError(error.NotAnObject, solution.readIntegerField(gpa, "[1, 2]", "a"));
    try std.testing.expectError(error.NotAnObject, solution.readIntegerField(gpa, "42", "a"));
}

test "readIntegerField rejects fields that are not integers" {
    try std.testing.expectError(error.NotAnInteger, solution.readIntegerField(gpa, "{\"a\": \"1\"}", "a"));
    try std.testing.expectError(error.NotAnInteger, solution.readIntegerField(gpa, "{\"a\": 1.5}", "a"));
    try std.testing.expectError(error.NotAnInteger, solution.readIntegerField(gpa, "{\"a\": null}", "a"));
}

test "readIntegerField rejects malformed JSON" {
    try std.testing.expectError(error.SyntaxError, solution.readIntegerField(gpa, "{\"a\" 1}", "a"));
}
