# T06: Arena Allocator

## Description

Keep every allocation of a document in one arena and release them all with a single call.

## Requirements

- `Document` has the fields `arena: std.heap.ArenaAllocator` and `lines: []const []const u8`, and every allocation of a `Document` comes from its `arena`.
- `init(gpa: Allocator, text: []const u8) Allocator.Error!Document` splits `text` on `'\n'` into `lines`, removing one trailing `'\r'` from each line. A trailing `'\n'` does not start a new line, and empty `text` has no lines. Lines are copies, independent of `text`.
- `deinit(self: *Document) void` frees all memory of the document by deinitializing `arena`.
- `longestLine(self: *const Document) ?[]const u8` returns the first longest line, or `null` when there are no lines.
- `appendLine(self: *Document, line: []const u8) Allocator.Error!void` adds a copy of `line` after the last line.
- `init` returns `error.OutOfMemory` when an allocation fails and leaks nothing.

## Docs

- [Choosing an Allocator](https://ziglang.org/documentation/0.17.1/#Choosing-an-Allocator)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [std.heap.ArenaAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.ArenaAllocator)
- [std.mem.splitScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.splitScalar)
- [std.mem.endsWith](https://ziglang.org/documentation/0.17.1/std/#std.mem.endsWith)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)

## Done When

- `zig build test -Dmodule=07 -Dtask=06` passes.
