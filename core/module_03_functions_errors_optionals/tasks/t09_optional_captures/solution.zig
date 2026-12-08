/// Text being read.
pub var input: []const u8 = "";

/// Index of the next unread byte of `input`.
pub var position: usize = 0;

/// Sets `input` to `text` and `position` to `0`.
pub fn start(text: []const u8) void {
    input = text;
    position = 0;
}

/// Returns the next unread byte and advances, or `null` at the end of `input`.
pub fn nextByte() ?u8 {
    if (position < input.len) {
        defer position += 1;

        return input[position];
    } else {
        return null;
    }
}

/// Returns the next unread byte without advancing, or `null` at the end of `input`.
pub fn peekByte() ?u8 {
    return if (position < input.len) input[position] else null;
}

/// Returns the next digit and advances, `null` at the end of `input`,
/// or `error.InvalidCharacter` without advancing when the next byte is not a digit.
pub fn nextDigit() error{InvalidCharacter}!?u4 {
    if (position < input.len) {
        return switch (input[position]) {
            '0'...'9' => |d| {
                defer position += 1;

                return @intCast(d - '0');
            },
            else => error.InvalidCharacter,
        };
    } else {
        return null;
    }
}

/// Returns the sum of every remaining digit.
pub fn sumDigits() error{InvalidCharacter}!u32 {
    var sum: u32 = 0;

    while (try nextDigit()) |v| {
        sum += v;
    }

    return sum;
}

/// Reads every remaining byte and returns how many equal `needle`.
pub fn countRemaining(needle: u8) usize {
    var count: usize = 0;

    while (nextByte()) |v| {
        if (v == needle) {
            count += 1;
        }
    }

    return count;
}

/// Advances past every space and returns the next unread byte without consuming it,
/// or `null` when only spaces remain.
pub fn skipSpaces() ?u8 {
    while (peekByte()) |v| {
        if (v != ' ') {
            return v;
        } else {
            position += 1;
        }
    }

    return null;
}
