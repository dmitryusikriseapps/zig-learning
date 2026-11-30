# T10: CSV Line Parser

## Description

Parse one CSV line into fields stored in caller buffers, look up columns, and write fields back as a CSV line.

## Requirements

- `ParseError = error{ UnterminatedQuote, InvalidQuote, TooManyFields, NoSpaceLeft }`.
- `parseLine(line: []const u8, storage: []u8, fields: [][]const u8) ParseError![]const []const u8` splits `line` on `,`, writes each field's content into `storage` one after another, points `fields[i]` at field `i`'s content in `storage` and returns `fields[0..count]`.
- An empty `line` has one empty field, and a `,` at the end of `line` is followed by an empty field.
- An unquoted field is taken verbatim and must not contain `"`.
- A field that starts with `"` is quoted: it ends at the next `"` not followed by another `"`, each `""` inside it is one `"`, and `,` inside it is content.
- `parseLine` returns `error.UnterminatedQuote` when a quoted field has no closing `"`, `error.InvalidQuote` when an unquoted field contains `"` or a closing `"` is followed by a byte other than `,`, `error.TooManyFields` when `line` has more than `fields.len` fields, and `error.NoSpaceLeft` when the field contents do not fit in `storage`. The first problem found scanning `line` from left to right is reported.
- `findColumn(header: []const []const u8, name: []const u8) ?usize` returns the index of the first header entry equal to `name` after trimming ASCII whitespace from the entry and ignoring ASCII case, or `null`.
- `writeLine(fields: []const []const u8, out: []u8) error{NoSpaceLeft}![]u8` writes `fields` joined by `,` into `out`, quoting a field and doubling its `"` when it contains `,` or `"`, and returns the written part of `out`; it returns `error.NoSpaceLeft` when the line does not fit.
- `parseLine` reverses `writeLine`.

## Docs

- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Slicing by Length](https://ziglang.org/documentation/0.17.1/#Slicing-by-Length)
- [@memcpy](https://ziglang.org/documentation/0.17.1/#memcpy)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [std.mem.findScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.findScalar)
- [std.mem.findAny](https://ziglang.org/documentation/0.17.1/std/#std.mem.findAny)
- [std.mem.trim](https://ziglang.org/documentation/0.17.1/std/#std.mem.trim)
- [std.ascii.eqlIgnoreCase](https://ziglang.org/documentation/0.17.1/std/#std.ascii.eqlIgnoreCase)
- [std.ascii.whitespace](https://ziglang.org/documentation/0.17.1/std/#std.ascii.whitespace)

## Done When

- `zig build test -Dmodule=05 -Dtask=10` passes.
