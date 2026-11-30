/// Error returned for an hour outside `0..=23`.
pub const HourError = error{InvalidHour};

/// Error returned for a minute outside `0..=59`.
pub const MinuteError = error{InvalidMinute};

/// Errors returned for an invalid time of day.
pub const TimeError = HourError || MinuteError;

/// Errors returned for an invalid duration.
pub const DurationError = TimeError || error{EndBeforeStart};

/// Returns `hour` when it is in `0..=23`, otherwise `error.InvalidHour`.
pub fn validateHour(hour: u8) HourError!u5 {
    _ = hour;
    @panic("TODO");
}

/// Returns `minute` when it is in `0..=59`, otherwise `error.InvalidMinute`.
pub fn validateMinute(minute: u8) MinuteError!u6 {
    _ = minute;
    @panic("TODO");
}

/// Returns `hour * 60 + minute`, validating `hour` before `minute`.
pub fn minutesSinceMidnight(hour: u8, minute: u8) TimeError!u11 {
    _ = hour;
    _ = minute;
    @panic("TODO");
}

/// Returns the minutes from the start time to the end time of the same day.
pub fn durationMinutes(start_hour: u8, start_minute: u8, end_hour: u8, end_minute: u8) DurationError!u11 {
    _ = start_hour;
    _ = start_minute;
    _ = end_hour;
    _ = end_minute;
    @panic("TODO");
}
