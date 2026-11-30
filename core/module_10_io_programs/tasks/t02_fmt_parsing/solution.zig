const std = @import("std");

/// Errors returned by `parsePort`.
pub const PortError = std.fmt.ParseIntError || error{ReservedPort};

/// Errors returned by `parseHexColor`.
pub const ColorError = std.fmt.ParseIntError || error{InvalidFormat};

/// Errors returned by `parseTemperature`.
pub const TemperatureError = std.fmt.ParseFloatError || error{MissingUnit};

/// Errors returned by `formatPercent`.
pub const RatioError = std.mem.PrintError || error{DivisionByZero};

/// Parses a decimal port number in `1..65535`.
pub fn parsePort(text: []const u8) PortError!u16 {
    _ = text;
    @panic("TODO");
}

/// Parses a `#RRGGBB` color.
pub fn parseHexColor(text: []const u8) ColorError!u24 {
    _ = text;
    @panic("TODO");
}

/// Parses a number followed by `C` or `F` and returns degrees Celsius.
pub fn parseTemperature(text: []const u8) TemperatureError!f64 {
    _ = text;
    @panic("TODO");
}

/// Writes `<h>h <mm>m <ss>s` into `buffer` and returns the written part.
pub fn formatDuration(buffer: []u8, seconds: u32) std.mem.PrintError![]u8 {
    _ = buffer;
    _ = seconds;
    @panic("TODO");
}

/// Writes `part / whole` as a percentage with one decimal digit into `buffer` and returns the written part.
pub fn formatPercent(buffer: []u8, part: u32, whole: u32) RatioError![]u8 {
    _ = buffer;
    _ = part;
    _ = whole;
    @panic("TODO");
}
