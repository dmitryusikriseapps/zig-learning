# T09: JSON

## Description

Parse JSON task lists into structs, serialize tasks back to JSON and inspect untyped JSON values.

## Requirements

- `Task{ id: u32, title: []const u8, done: bool = false, tags: []const []const u8 = &.{} }` is one task.
- `ParseError = std.json.ParseError(std.json.Scanner)`.
- `parseTasks(gpa: std.mem.Allocator, text: []const u8) ParseError!std.json.Parsed([]Task)` parses a JSON array of task objects; unknown fields are ignored; missing `done` and `tags` take their defaults; the caller calls `deinit` on the result.
- `parseTasks` returns `error.SyntaxError` for malformed JSON, `error.UnexpectedEndOfInput` for truncated JSON, `error.MissingField` when `id` or `title` is missing, `error.UnexpectedToken` for a value of the wrong JSON type, `error.Overflow` when `id` does not fit in `u32` and `error.DuplicateField` for a repeated field.
- `writeTask(w: *std.Io.Writer, task: Task) std.Io.Writer.Error!void` writes `task` as minified JSON with the fields `id`, `title`, `done` and `tags` in that order.
- `FilterError = ParseError || std.Io.Writer.Error`.
- `writePending(gpa: std.mem.Allocator, text: []const u8, w: *std.Io.Writer) FilterError!void` parses `text` like `parseTasks` and writes the tasks whose `done` is `false` as a JSON array indented with 2 spaces, in input order.
- `FieldError = ParseError || error{ NotAnObject, NotAnInteger }`.
- `readIntegerField(gpa: std.mem.Allocator, text: []const u8, name: []const u8) FieldError!?i64` parses any JSON document and returns the integer value of the top-level field `name`, or `null` when the field is missing; a document that is not an object returns `error.NotAnObject`; a field that is not an integer returns `error.NotAnInteger`.
- Every function frees all memory it allocates before returning, except the result of `parseTasks`.

## Docs

- [std.json](https://ziglang.org/documentation/0.17.1/std/#std.json)
- [std.json.parseFromSlice](https://ziglang.org/documentation/0.17.1/std/#std.json.parseFromSlice)
- [std.json.ParseOptions](https://ziglang.org/documentation/0.17.1/std/#std.json.ParseOptions)
- [std.json.Parsed](https://ziglang.org/documentation/0.17.1/std/#std.json.Parsed)
- [std.json.ParseError](https://ziglang.org/documentation/0.17.1/std/#std.json.ParseError)
- [std.json.Value](https://ziglang.org/documentation/0.17.1/std/#std.json.Value)
- [std.json.Stringify.value](https://ziglang.org/documentation/0.17.1/std/#std.json.Stringify.value)
- [std.json.Stringify.Options](https://ziglang.org/documentation/0.17.1/std/#std.json.Stringify.Options)

## Done When

- `zig build test -Dmodule=10 -Dtask=09` passes.
