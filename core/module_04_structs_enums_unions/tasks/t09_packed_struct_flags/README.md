# T09: Packed Struct Flags

## Description

Model Unix file permission bits as packed structs that convert to and from their backing integer.

## Requirements

- `Rwx` is `packed struct(u3)` with the fields `execute: bool = false`, `write: bool = false`, `read: bool = false` in this order, so its backing integer is one octal permission digit.
- `Who` is an enum with the tags `owner`, `group`, `other`.
- `Access` is an enum with the tags `read`, `write`, `execute`.
- `Mode` is `packed struct(u9)` with the fields `other: Rwx = .{}`, `group: Rwx = .{}`, `owner: Rwx = .{}` in this order, so `0o754` gives the owner `7`, the group `5` and others `4`.
- `fromBits(bits: u9) Mode` returns the mode with the bit pattern `bits`.
- `toBits(self: Mode) u9` returns the bit pattern of `self`.
- `get(self: Mode, who: Who) Rwx` returns the permissions of `who`.
- `set(self: *Mode, who: Who, rwx: Rwx) void` replaces the permissions of `who`.
- `allows(self: Mode, who: Who, access: Access) bool` returns whether `who` has `access`.
- `withoutWrite(self: Mode) Mode` returns a copy of `self` with every write bit cleared.

## Docs

- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)
- [@fromBackingInt](https://ziglang.org/documentation/0.17.1/#fromBackingInt)
- [Integer Literals](https://ziglang.org/documentation/0.17.1/#Integer-Literals)

## Done When

- `zig build test -Dmodule=04 -Dtask=09` passes.
