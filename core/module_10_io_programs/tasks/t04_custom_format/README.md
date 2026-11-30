# T04: Custom Format

## Description

Give structs and a tagged union `format` methods so they print with the `{f}` specifier.

## Requirements

- Every `format` method has the signature `pub fn format(self: @This(), w: *std.Io.Writer) std.Io.Writer.Error!void` and returns `error.WriteFailed` when `w` cannot accept all bytes.
- `Point{ x: i32, y: i32 }` formats as `(<x>, <y>)`.
- `Version{ major: u16, minor: u16, patch: u16, pre: ?[]const u8 = null }` formats as `<major>.<minor>.<patch>`, followed by `-<pre>` when `pre` is not `null`.
- `Temperature = union(enum) { celsius: f32, fahrenheit: f32 }` formats as the value with exactly one decimal digit followed by ` °C` or ` °F`.
- `Polyline{ points: []const Point }` formats as `[`, the points formatted with `Point.format` and separated by ` -> `, then `]`.
- `Row{ label: []const u8, value: u32 }` formats as `label` left-aligned and padded with spaces to 10 bytes, followed by `value` right-aligned and padded with spaces to 6 bytes; longer labels and values are not truncated.

## Docs

- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [std.Io.Writer.print](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.print)
- [std.Io.Writer.writeAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.writeAll)
- [std.fmt](https://ziglang.org/documentation/0.17.1/std/#std.fmt)
- [std.testing.expectFmt](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectFmt)

## Done When

- `zig build test -Dmodule=10 -Dtask=04` passes.
