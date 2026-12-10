# T11: Pointer Qualifiers

## Description

Remove `const` where the caller knows the memory is mutable, convert between pointers and addresses,
access simulated device registers through `volatile` pointers, and represent address zero with
`allowzero`.

## Requirements

- `Entry` has the fields `key: u32` and `value: i32`.
- `findEntry(entries: []const Entry, key: u32) ?*const Entry` returns a pointer to the first entry
  whose `key` equals `key`, or `null`.
- `findEntryMut(entries: []Entry, key: u32) ?*Entry` does the same for a mutable table. It calls
  `findEntry` instead of repeating the search and removes `const` from the result with `@constCast`,
  which is valid because the entries it points into are mutable.
- `trimSpacesMut(text: []u8) []u8` returns the slice of `text` without leading and trailing `' '`
  bytes (other whitespace is kept). It calls `std.mem.trim`, which returns a `[]const u8`, and
  removes `const` with `@constCast`. The result shares memory with `text`.
- `tagPointer(ptr: *u32, tag: u2) usize` returns the address of `ptr` with `tag` stored in its two
  lowest bits. Those bits of a `*u32` address are always zero, because `u32` is 4-byte aligned.
- `untagPointer(tagged: usize) *u32` returns the pointer whose address is `tagged` with the two
  lowest bits cleared, so `untagPointer(tagPointer(p, t)) == p`. Callers guarantee `tagged` was
  returned by `tagPointer`.
- `tagOf(tagged: usize) u2` returns the tag stored in `tagged`, so `tagOf(tagPointer(p, t)) == t`.
- A simulated device is a block of four `u32` registers, indexed by `status_index` (`0`),
  `data_index` (`1`), `control_index` (`2`) and `count_index` (`3`). The status register has
  `ready_bit` (`0b01`) and `error_bit` (`0b10`); the control register has `enable_bit` (`0b01`). The
  block lives in an ordinary `[4]u32`, and the functions below access it only through `volatile`
  pointers.
- `setBits(reg: *volatile u32, mask: u32) void` sets the bits of `mask` in the register `reg` points
  to and keeps its other bits.
- `waitReady(status: *const volatile u32, max_polls: usize) bool` reads the status register up to
  `max_polls` times and returns `true` as soon as a read has `ready_bit` set, or `false` after
  `max_polls` reads without it. With `max_polls == 0` it reads nothing and returns `false`.
- `transmit(regs: [*]volatile u32, bytes: []const u8) error{ Disabled, DeviceError, Busy }!void`
  sends `bytes` in order:
  - when the control register does not have `enable_bit`, it returns `error.Disabled` before reading
    the status register or writing anything;
  - before each byte it reads the status register once: with `error_bit` set it returns
    `error.DeviceError`, otherwise without `ready_bit` it returns `error.Busy`;
  - it then writes the byte into the data register and adds `1` to the count register, wrapping from
    `4_294_967_295` to `0`;
  - it writes no other register. Bytes sent before an error stay sent.
- `fromOptional(ptr: ?*const u32) *allowzero const u32` returns a pointer with the address of `ptr`;
  `null` becomes address `0`.
- `toOptional(ptr: *allowzero const u32) ?*const u32` returns `null` when the address of `ptr` is
  `0`, and a pointer with the same address otherwise.
- No function dereferences a pointer with address `0`.

## Docs

- [@constCast](https://ziglang.org/documentation/0.17.1/#constCast)
- [Type Coercion: Stricter Qualification](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Stricter-Qualification)
- [@ptrFromInt](https://ziglang.org/documentation/0.17.1/#ptrFromInt)
- [@intFromPtr](https://ziglang.org/documentation/0.17.1/#intFromPtr)
- [Alignment](https://ziglang.org/documentation/0.17.1/#Alignment)
- [volatile](https://ziglang.org/documentation/0.17.1/#volatile)
- [allowzero](https://ziglang.org/documentation/0.17.1/#allowzero)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Pointer Cast Invalid Null](https://ziglang.org/documentation/0.17.1/#Pointer-Cast-Invalid-Null)
- [@ptrCast](https://ziglang.org/documentation/0.17.1/#ptrCast)
- [@truncate](https://ziglang.org/documentation/0.17.1/#truncate)
- [std.mem.trim](https://ziglang.org/documentation/0.17.1/std/#std.mem.trim)

## Done When

- `zig build test -Dmodule=06 -Dtask=11` passes.
