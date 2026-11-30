# T06: Pointer Casts and Bytes

## Description

View integers and floats as raw bytes and decode bytes with an explicit endianness.

## Requirements

- `writeLittle(value: u32) [4]u8` returns the little-endian bytes of `value`.
- `readBig(bytes: *const [4]u8) u32` returns the `u32` encoded big-endian in `bytes`.
- `byteView(value: *const u32) *const [4]u8` returns a pointer to the bytes of the variable `value` points to, in memory order.
- `isLittleEndian() bool` returns whether the target stores the least significant byte first, determined by inspecting the bytes of an integer.
- `wordAt(bytes: *align(4) const [8]u8, index: u1) u32` returns the `index`-th native-endian `u32` stored in `bytes`, reading memory directly without copying.
- `storeFloat(bytes: *align(4) [4]u8, value: f32) void` writes `value` into `bytes` in native byte order.

## Docs

- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [@ptrCast](https://ziglang.org/documentation/0.17.1/#ptrCast)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [Alignment](https://ziglang.org/documentation/0.17.1/#Alignment)
- [std.mem.asBytes](https://ziglang.org/documentation/0.17.1/std/#std.mem.asBytes)
- [std.mem.bytesAsValue](https://ziglang.org/documentation/0.17.1/std/#std.mem.bytesAsValue)
- [std.mem.readInt](https://ziglang.org/documentation/0.17.1/std/#std.mem.readInt)
- [std.mem.writeInt](https://ziglang.org/documentation/0.17.1/std/#std.mem.writeInt)

## Done When

- `zig build test -Dmodule=06 -Dtask=06` passes.
