# T04: Catch Defaults

## Description

Read a temperature sensor whose raw values can signal errors, and handle those errors in place with `catch`.

## Requirements

- `pub const SensorError = error{ Disconnected, OutOfRange };`
- `readSensor(raw: u16) SensorError!i16` returns `raw - 1000` for `raw` in `0..=4000`; `error.Disconnected` when `raw == 0xFFFF`; `error.OutOfRange` for every other `raw` above `4000`.
- `readingOrZero(raw: u16) i16` returns `readSensor(raw)`, or `0` on any error.
- `readingOr(raw: u16, fallback: i16) i16` returns `readSensor(raw)`, or `fallback` on any error.
- `readingOrNull(raw: u16) ?i16` returns `readSensor(raw)`, or `null` on any error.
- `readingClamped(raw: u16) i16` returns `readSensor(raw)`; `3000` for `error.OutOfRange`; `-1000` for `error.Disconnected`.
- `readingAssumeValid(raw: u16) i16` returns `readSensor(raw)`. Callers guarantee `raw` is in `0..=4000`.
- Every function except `readSensor` calls `readSensor` and handles its errors with `catch`.

## Docs

- [catch](https://ziglang.org/documentation/0.17.1/#catch)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Error Union Type](https://ziglang.org/documentation/0.17.1/#Error-Union-Type)
- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)
- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [unreachable](https://ziglang.org/documentation/0.17.1/#unreachable)

## Done When

- `zig build test -Dmodule=03 -Dtask=04` passes.
