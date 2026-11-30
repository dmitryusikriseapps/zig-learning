# T08: Errdefer Rollback

## Description

Acquire limited resources tracked in namespace-level counters and roll back partial work with `errdefer` when a step fails.

## Requirements

- `pub const ResourceError = error{ TooManyFiles, OutOfSpace };`
- `pub var open_files: u32 = 0;`, `pub var reserved_bytes: u64 = 0;`, `pub var max_open_files: u32 = 4;` and `pub var capacity_bytes: u64 = 1024;` hold the state.
- `reset() void` restores all four variables to the values above.
- `openFile() ResourceError!void` increments `open_files`, or returns `error.TooManyFiles` when `open_files == max_open_files`.
- `closeFile() void` decrements `open_files`. Callers guarantee `open_files > 0`.
- `reserve(bytes: u64) ResourceError!void` adds `bytes` to `reserved_bytes`, or returns `error.OutOfSpace` when the new total would exceed `capacity_bytes`.
- `release(bytes: u64) void` subtracts `bytes` from `reserved_bytes`. Callers guarantee `bytes <= reserved_bytes`.
- `openAndReserve(bytes: u64) ResourceError!void` opens one file, then reserves `bytes`; on any error it leaves all counters unchanged.
- `openMany(count: u32, bytes_each: u64) ResourceError!void` calls `openAndReserve(bytes_each)` `count` times; on any error it leaves all counters unchanged.
- Failed operations never change a counter; rollback uses `errdefer`.

## Docs

- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [defer](https://ziglang.org/documentation/0.17.1/#defer)
- [try](https://ziglang.org/documentation/0.17.1/#try)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Namespace-Level Variables](https://ziglang.org/documentation/0.17.1/#Namespace-Level-Variables)
- [while](https://ziglang.org/documentation/0.17.1/#while)

## Done When

- `zig build test -Dmodule=03 -Dtask=08` passes.
