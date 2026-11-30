/// Errors reported by the sensor.
pub const SensorError = error{ Disconnected, OutOfRange };

/// Returns `raw - 1000` for `raw` in `0..=4000`, `error.Disconnected` for `0xFFFF`,
/// or `error.OutOfRange` for every other `raw` above `4000`.
pub fn readSensor(raw: u16) SensorError!i16 {
    _ = raw;
    @panic("TODO");
}

/// Returns `readSensor(raw)`, or `0` on any error.
pub fn readingOrZero(raw: u16) i16 {
    _ = raw;
    @panic("TODO");
}

/// Returns `readSensor(raw)`, or `fallback` on any error.
pub fn readingOr(raw: u16, fallback: i16) i16 {
    _ = raw;
    _ = fallback;
    @panic("TODO");
}

/// Returns `readSensor(raw)`, or `null` on any error.
pub fn readingOrNull(raw: u16) ?i16 {
    _ = raw;
    @panic("TODO");
}

/// Returns `readSensor(raw)`, `3000` for `error.OutOfRange` or `-1000` for `error.Disconnected`.
pub fn readingClamped(raw: u16) i16 {
    _ = raw;
    @panic("TODO");
}

/// Returns `readSensor(raw)`. Callers guarantee `raw` is in `0..=4000`.
pub fn readingAssumeValid(raw: u16) i16 {
    _ = raw;
    @panic("TODO");
}
