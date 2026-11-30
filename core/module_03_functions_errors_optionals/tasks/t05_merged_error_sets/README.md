# T05: Merged Error Sets

## Description

Validate times of day and durations, combining small error sets into larger ones with `||`.

## Requirements

- `pub const HourError = error{InvalidHour};`
- `pub const MinuteError = error{InvalidMinute};`
- `pub const TimeError = HourError || MinuteError;`
- `pub const DurationError = TimeError || error{EndBeforeStart};`
- `validateHour(hour: u8) HourError!u5` returns `hour` when it is in `0..=23`, otherwise `error.InvalidHour`.
- `validateMinute(minute: u8) MinuteError!u6` returns `minute` when it is in `0..=59`, otherwise `error.InvalidMinute`.
- `minutesSinceMidnight(hour: u8, minute: u8) TimeError!u11` returns `hour * 60 + minute`, validating `hour` before `minute`.
- `durationMinutes(start_hour: u8, start_minute: u8, end_hour: u8, end_minute: u8) DurationError!u11` returns the minutes from the start time to the end time of the same day; it validates the start time before the end time and returns `error.EndBeforeStart` when the end time is earlier than the start time.

## Docs

- [Merging Error Sets](https://ziglang.org/documentation/0.17.1/#Merging-Error-Sets)
- [Error Set Type](https://ziglang.org/documentation/0.17.1/#Error-Set-Type)
- [Type Coercion: Error Unions](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Error-Unions)
- [try](https://ziglang.org/documentation/0.17.1/#try)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)

## Done When

- `zig build test -Dmodule=03 -Dtask=05` passes.
