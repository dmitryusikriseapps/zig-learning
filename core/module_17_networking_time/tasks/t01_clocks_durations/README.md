# T01: Clocks and Durations

## Description

Read the clocks of an `std.Io`, measure elapsed time with timestamps and durations, sleep, and parse
and format durations.

## Requirements

- Every clock reading goes through `io` (`std.Io.Clock.now` or `std.Io.Timestamp.untilNow`); with
  `std.Io.failing` every clock reads as `std.Io.Timestamp.zero`.
- `Stopwatch` has fields `clock: std.Io.Clock`, `started: std.Io.Timestamp` and
  `last_lap: std.Io.Timestamp`.
- `Stopwatch.start(io: std.Io, clock: std.Io.Clock) Stopwatch` reads `clock` once and stores that
  timestamp in both `started` and `last_lap`.
- `Stopwatch.elapsed(self: *const Stopwatch, io: std.Io) std.Io.Duration` returns the time from
  `started` to now on the stopwatch's clock.
- `Stopwatch.lap(self: *Stopwatch, io: std.Io) std.Io.Duration` reads the clock once, returns the
  time from `last_lap` to that reading and stores the reading in `last_lap`.
- `sleepMeasured(io: std.Io, duration: std.Io.Duration) std.Io.Cancelable!std.Io.Duration` sleeps
  for `duration` on the `awake` clock and returns the time the sleep really took, measured on the
  `awake` clock.
- `resolution(io: std.Io, clock: std.Io.Clock) ?std.Io.Duration` returns the resolution of `clock`,
  or `null` when reading it fails or the resolution is zero (unsupported clock).
- `unixMillis(io: std.Io) i64` returns the `real` clock as whole milliseconds since the Unix epoch.
- `ParseError` is `error{ InvalidDuration, Overflow }`.
- `parseDuration(text: []const u8) ParseError!std.Io.Duration` parses one or more groups of decimal
  digits followed by a unit, such as `1h30m`, `250ms` or `2s500ms`, and returns their sum. A group's
  digits are the longest run of `0`–`9`, its unit is the longest run of other bytes after them, and
  units are `ns`, `us`, `ms`, `s`, `m`, `h` and `d`. Groups may repeat and come in any order.
- Empty text, a group without digits or without a unit, and an unknown unit return
  `error.InvalidDuration`. Digits that do not fit in a `u64`, or a sum above `std.math.maxInt(i64)`
  nanoseconds, return `error.Overflow`.
- `writeClock(w: *std.Io.Writer, d: std.Io.Duration) std.Io.Writer.Error!void` writes `d` as
  `H:MM:SS.mmm`: whole hours without padding (days count as hours), then minutes and seconds padded
  to 2 digits and milliseconds padded to 3 digits. Time below a millisecond is dropped. A negative
  duration is written as `-` followed by its absolute value.
- `writeStats(w: *std.Io.Writer, label: []const u8, samples: []const std.Io.Duration) std.Io.Writer.Error!void`
  writes `<label>: n=<count> min=<min> avg=<avg> max=<max>\n` with each duration printed by
  `std.Io.Duration.format` through `{f}`. `avg` is the sum of the samples divided by their count,
  rounded toward zero to whole nanoseconds. Without samples it writes `<label>: n=0\n`.
- The writing functions return `error.WriteFailed` when `w` cannot accept all bytes.

## Docs

- [std.Io.Clock](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock)
- [std.Io.Clock.now](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.now)
- [std.Io.Clock.resolution](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.resolution)
- [std.Io.Timestamp](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timestamp)
- [std.Io.Timestamp.durationTo](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timestamp.durationTo)
- [std.Io.Timestamp.untilNow](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timestamp.untilNow)
- [std.Io.Duration](https://ziglang.org/documentation/0.17.1/std/#std.Io.Duration)
- [std.Io.Duration.format](https://ziglang.org/documentation/0.17.1/std/#std.Io.Duration.format)
- [std.Io.sleep](https://ziglang.org/documentation/0.17.1/std/#std.Io.sleep)
- [std.Io.failing](https://ziglang.org/documentation/0.17.1/std/#std.Io.failing)
- [std.time](https://ziglang.org/documentation/0.17.1/std/#std.time)
- [std.math.mul](https://ziglang.org/documentation/0.17.1/std/#std.math.mul)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [@abs](https://ziglang.org/documentation/0.17.1/#abs)
- [@divTrunc](https://ziglang.org/documentation/0.17.1/#divTrunc)

## Done When

- `zig build test -Dmodule=17 -Dtask=01` passes.
