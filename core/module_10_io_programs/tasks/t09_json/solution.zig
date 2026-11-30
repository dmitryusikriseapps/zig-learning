const std = @import("std");

/// One task of a to-do list.
pub const Task = struct {
    id: u32,
    title: []const u8,
    done: bool = false,
    tags: []const []const u8 = &.{},
};

/// Errors returned while parsing JSON text.
pub const ParseError = std.json.ParseError(std.json.Scanner);

/// Errors returned by `writePending`.
pub const FilterError = ParseError || std.Io.Writer.Error;

/// Errors returned by `readIntegerField`.
pub const FieldError = ParseError || error{ NotAnObject, NotAnInteger };

/// Parses a JSON array of tasks; the caller calls `deinit` on the result.
pub fn parseTasks(gpa: std.mem.Allocator, text: []const u8) ParseError!std.json.Parsed([]Task) {
    _ = gpa;
    _ = text;
    @panic("TODO");
}

/// Writes `task` as minified JSON.
pub fn writeTask(w: *std.Io.Writer, task: Task) std.Io.Writer.Error!void {
    _ = w;
    _ = task;
    @panic("TODO");
}

/// Writes the tasks of `text` that are not done as a JSON array indented with 2 spaces.
pub fn writePending(gpa: std.mem.Allocator, text: []const u8, w: *std.Io.Writer) FilterError!void {
    _ = gpa;
    _ = text;
    _ = w;
    @panic("TODO");
}

/// Returns the integer value of the top-level field `name`, or `null` when it is missing.
pub fn readIntegerField(gpa: std.mem.Allocator, text: []const u8, name: []const u8) FieldError!?i64 {
    _ = gpa;
    _ = text;
    _ = name;
    @panic("TODO");
}
