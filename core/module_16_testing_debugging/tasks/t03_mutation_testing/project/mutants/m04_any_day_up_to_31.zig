//! Mutant: parse accepts any day from 1 to 31, such as 2023-02-30.

const std = @import("std");

pub const Weekday = enum { monday, tuesday, wednesday, thursday, friday, saturday, sunday };

pub const ParseError = error{ InvalidFormat, InvalidDate };

/// Returns whether `year` has 366 days.
pub fn isLeapYear(year: u16) bool {
    return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0);
}

/// Returns the number of days of `month` (1 to 12) in `year`.
pub fn daysInMonth(year: u16, month: u8) u8 {
    const lengths = [12]u8{ 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
    if (month == 2 and isLeapYear(year)) return 29;
    return lengths[month - 1];
}

/// Returns whether the year, month and day form a date in the supported range.
pub fn isValid(year: u16, month: u8, day: u8) bool {
    if (year < 1 or year > 9999) return false;
    if (month < 1 or month > 12) return false;
    return day >= 1 and day <= daysInMonth(year, month);
}

pub const Date = struct {
    year: u16,
    month: u8,
    day: u8,

    /// Parses `YYYY-MM-DD` with exactly four, two and two digits.
    pub fn parse(text: []const u8) ParseError!Date {
        if (text.len != 10 or text[4] != '-' or text[7] != '-') return error.InvalidFormat;
        const year = parseDigits(u16, text[0..4]) orelse return error.InvalidFormat;
        const month = parseDigits(u8, text[5..7]) orelse return error.InvalidFormat;
        const day = parseDigits(u8, text[8..10]) orelse return error.InvalidFormat;
        if (year < 1 or month < 1 or month > 12 or day < 1 or day > 31) return error.InvalidDate;
        return .{ .year = year, .month = month, .day = day };
    }

    fn parseDigits(comptime T: type, digits: []const u8) ?T {
        var value: T = 0;
        for (digits) |c| {
            if (!std.ascii.isDigit(c)) return null;
            value = value * 10 + (c - '0');
        }
        return value;
    }

    /// Writes the date as `YYYY-MM-DD`.
    pub fn format(self: Date, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.print("{d:0>4}-{d:0>2}-{d:0>2}", .{ self.year, self.month, self.day });
    }

    /// Returns the position of the date in its year, from 1 for January 1.
    pub fn dayOfYear(self: Date) u16 {
        var total: u16 = self.day;
        var month: u8 = 1;
        while (month < self.month) : (month += 1) total += daysInMonth(self.year, month);
        return total;
    }

    /// Returns the number of days since 1970-01-01, negative for earlier dates.
    pub fn toDays(self: Date) i32 {
        const y: i32 = @as(i32, self.year) - @intFromBool(self.month <= 2);
        const era = @divFloor(y, 400);
        const year_of_era = y - era * 400;
        const shifted_month = @mod(@as(i32, self.month) + 9, 12);
        const day_of_year = @divFloor(153 * shifted_month + 2, 5) + @as(i32, self.day) - 1;
        const day_of_era = year_of_era * 365 + @divFloor(year_of_era, 4) - @divFloor(year_of_era, 100) + day_of_year;
        return era * 146097 + day_of_era - 719468;
    }

    /// Returns the date `days` days after 1970-01-01. Callers guarantee that it is in the supported range.
    pub fn fromDays(days: i32) Date {
        const z = days + 719468;
        const era = @divFloor(z, 146097);
        const day_of_era = z - era * 146097;
        const year_of_era = @divFloor(day_of_era - @divFloor(day_of_era, 1460) + @divFloor(day_of_era, 36524) - @divFloor(day_of_era, 146096), 365);
        const day_of_year = day_of_era - (365 * year_of_era + @divFloor(year_of_era, 4) - @divFloor(year_of_era, 100));
        const shifted_month = @divFloor(5 * day_of_year + 2, 153);
        const day = day_of_year - @divFloor(153 * shifted_month + 2, 5) + 1;
        const month = if (shifted_month < 10) shifted_month + 3 else shifted_month - 9;
        const year = year_of_era + era * 400 + @intFromBool(month <= 2);
        return .{ .year = @intCast(year), .month = @intCast(month), .day = @intCast(day) };
    }

    /// Returns the day of the week.
    pub fn weekday(self: Date) Weekday {
        // 1970-01-01 was a Thursday.
        return @fromBackingInt(@intCast(@mod(self.toDays() + 3, 7)));
    }

    /// Returns the date `days` days later, or earlier for negative `days`. Callers guarantee that it is in the supported range.
    pub fn addDays(self: Date, days: i32) Date {
        return fromDays(self.toDays() + days);
    }

    /// Returns the number of days from `self` to `other`, negative when `other` is earlier.
    pub fn daysUntil(self: Date, other: Date) i32 {
        return other.toDays() - self.toDays();
    }

    /// Compares dates chronologically.
    pub fn order(self: Date, other: Date) std.math.Order {
        if (self.year != other.year) return std.math.order(self.year, other.year);
        if (self.month != other.month) return std.math.order(self.month, other.month);
        return std.math.order(self.day, other.day);
    }
};
