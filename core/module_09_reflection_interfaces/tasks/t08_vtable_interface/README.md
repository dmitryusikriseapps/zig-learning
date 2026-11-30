# T08: VTable Interface

## Description

Build a runtime-polymorphic byte sink interface from a type-erased pointer and a table of function pointers.

## Requirements

- `Sink` has fields `ptr: *anyopaque` and `vtable: *const Sink.VTable`.
- `Sink.VTable` has fields `write: *const fn (ptr: *anyopaque, bytes: []const u8) usize` and `reset: *const fn (ptr: *anyopaque) void`.
- `Sink.write(self: Sink, bytes: []const u8) usize` and `Sink.reset(self: Sink) void` call the matching vtable function with `ptr`.
- `Sink.writeAll(self: Sink, parts: []const []const u8) usize` writes every part in order and returns the total number of accepted bytes.
- `CountingSink` has field `count: usize = 0`; `sink(self: *CountingSink) Sink` returns a `Sink` whose `write` adds `bytes.len` to `count` and accepts every byte, and whose `reset` sets `count` to `0`.
- `BufferSink` has fields `buffer: []u8` and `len: usize = 0`; `sink(self: *BufferSink) Sink` returns a `Sink` whose `write` appends as many bytes as fit after `len` and returns that number, and whose `reset` sets `len` to `0`; `written(self: *const BufferSink) []const u8` returns the first `len` bytes of `buffer`.
- `TeeSink` has fields `first: Sink` and `second: Sink`; `sink(self: *TeeSink) Sink` returns a `Sink` whose `write` writes `bytes` to both sinks and returns the smaller accepted count, and whose `reset` resets both sinks.
- Each implementation recovers its concrete type from `ptr` with `@ptrCast` and `@alignCast`.

## Docs

- [opaque](https://ziglang.org/documentation/0.17.1/#opaque)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [@ptrCast](https://ziglang.org/documentation/0.17.1/#ptrCast)
- [@alignCast](https://ziglang.org/documentation/0.17.1/#alignCast)
- [std.mem.Allocator](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator)
- [std.mem.Allocator.VTable](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.VTable)

## Done When

- `zig build test -Dmodule=09 -Dtask=08` passes.
