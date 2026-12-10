//! Durations written as amounts with units, such as `1h30m`, `90s` or `2d`.

const std = @import("std");
const builtin = @import("builtin");

const seconds_per_minute = 60;
const seconds_per_hour = 60 * seconds_per_minute;
const seconds_per_day = 24 * seconds_per_hour;

/// A duration unit, from the largest to the smallest.
pub const Unit = enum {
    d,
    h,
    m,
    s,

    /// Returns the number of seconds in one `unit`.
    pub fn seconds(unit: Unit) u64 {
        return switch (unit) {
            .d => seconds_per_day,
            .h => seconds_per_hour,
            .m => seconds_per_minute,
            .s => 1,
        };
    }
};

pub const ParseError = error{ Empty, MissingAmount, MissingUnit, UnknownUnit, Overflow };

/// Splits a duration into pairs of an amount and a unit.
pub const Tokenizer = struct {
    text: []const u8,
    index: usize = 0,

    pub const Token = struct {
        amount: u64,
        unit: Unit,
    };

    pub fn init(text: []const u8) Tokenizer {
        return .{ .text = text };
    }

    /// Returns the next pair, or `null` at the end of the text.
    pub fn next(self: *Tokenizer) ParseError!?Token {
        if (self.index == self.text.len) return null;
        const start = self.index;
        while (self.index < self.text.len and std.ascii.isDigit(self.text[self.index])) self.index += 1;
        if (self.index == start) return error.MissingAmount;
        const amount = std.fmt.parseInt(u64, self.text[start..self.index], 10) catch return error.Overflow;
        if (self.index == self.text.len) return error.MissingUnit;
        const unit = std.meta.stringToEnum(Unit, self.text[self.index..][0..1]) orelse return error.UnknownUnit;
        self.index += 1;
        return .{ .amount = amount, .unit = unit };
    }
};

/// Returns the number of seconds in `text`, e.g. `90` for `1m30s`. Units may repeat and come in any order.
pub fn parse(text: []const u8) ParseError!u64 {
    if (text.len == 0) return error.Empty;
    var tokenizer: Tokenizer = .init(text);
    var total: u64 = 0;
    while (try tokenizer.next()) |token| {
        const part = std.math.mul(u64, token.amount, token.unit.seconds()) catch return error.Overflow;
        total = std.math.add(u64, total, part) catch return error.Overflow;
    }
    return total;
}

/// Writes `seconds` with the largest units first and without zero parts, e.g. `1h1s`; zero is `0s`.
pub fn format(seconds: u64, buffer: []u8) error{NoSpaceLeft}![]u8 {
    if (seconds == 0) return std.fmt.bufPrint(buffer, "0s", .{});
    var rest = seconds;
    var len: usize = 0;
    for ([_]Unit{ .d, .h, .m, .s }) |unit| {
        const amount = rest / unit.seconds();
        rest %= unit.seconds();
        if (amount == 0) continue;
        len += (try std.fmt.bufPrint(buffer[len..], "{d}{t}", .{ amount, unit })).len;
    }
    return buffer[0..len];
}

// TODO: make `test_support` empty outside of test builds and give it `expectRoundTrip`, as described in the README.
pub const test_support = struct {};

// TODO: replace this test with the tests described in the README.
test "TODO" {
    @panic("TODO");
}
