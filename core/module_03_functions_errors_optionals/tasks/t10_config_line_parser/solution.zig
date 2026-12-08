/// Errors returned for malformed configuration lines.
pub const ConfigError = error{ MissingEquals, EmptyKey, EmptyValue, InvalidNumber, Overflow, InvalidBool };

/// Returns whether `line` is blank or a comment.
pub fn isIgnorable(line: []const u8) bool {
    for (line) |c| {
        return switch (c) {
            ' ' => continue,
            '#' => true,
            else => false,
        };
    }

    return true;
}

/// Returns the index of the first `'='` in `line`, or `null`.
pub fn findEquals(line: []const u8) ?usize {
    for (line, 0..) |c, i| {
        return switch (c) {
            '=' => i,
            else => continue,
        };
    }

    return null;
}

// Returns the index of the first byte other than `' '` in `line` from `start` to `end`, or `null`.
fn trimStart(line: []const u8, start: usize, end: usize) ?usize {
    for (start..end) |i| {
        if (line[i] != ' ') {
            return i;
        }
    }

    return null;
}

// Returns the index of the last byte other than `' '` in `line` from `start` to `end`, or `null`.
fn trimEnd(line: []const u8, start: usize, end: usize) ?usize {
    var end_i: ?usize = null;

    for (start..end) |i| {
        if (line[i] != ' ') {
            end_i = i;
        }
    }

    return end_i;
}

/// Returns whether the key of `line` equals `key`.
pub fn keyMatches(line: []const u8, key: []const u8) ConfigError!bool {
    const equals_i = findEquals(line) orelse return ConfigError.MissingEquals;
    const key_start_i = trimStart(line, 0, equals_i) orelse return ConfigError.EmptyKey;
    const key_end_i = trimEnd(line, 0, equals_i).?;
    const key_len = key_end_i - key_start_i + 1;

    if (key_len != key.len) {
        return false;
    }

    for (key_start_i..key_end_i + 1, key) |i, c| {
        if (line[i] != c) {
            return false;
        }
    }

    return true;
}

fn checkEmpty(line: []const u8, start: usize, end: usize) bool {
    for (start..end) |i| {
        if (line[i] != ' ') {
            return false;
        }
    }

    return true;
}

fn checkLine(line: []const u8, equals_index: usize) ConfigError!void {
    const key_empty = checkEmpty(line, 0, equals_index);
    const value_empty = checkEmpty(line, equals_index + 1, line.len);

    if (key_empty) {
        return ConfigError.EmptyKey;
    }

    if (value_empty) {
        return ConfigError.EmptyValue;
    }
}

/// Returns the value of `line` read as unsigned decimal digits.
pub fn numberValue(line: []const u8) ConfigError!u32 {
    const equals_i = findEquals(line) orelse return ConfigError.MissingEquals;

    try checkLine(line, equals_i);

    const value_start_i = trimStart(line, equals_i + 1, line.len) orelse
        return ConfigError.EmptyValue;
    const value_end_i = trimEnd(line, equals_i + 1, line.len).?;

    var value: u32 = 0;

    for (value_start_i..value_end_i + 1) |i| {
        const c = line[i];

        switch (c) {
            '0'...'9' => {
                const mul_ov = @mulWithOverflow(value, 10);

                if (mul_ov[1] != 0) {
                    return ConfigError.Overflow;
                }

                const add_ov = @addWithOverflow(mul_ov[0], c - '0');

                if (add_ov[1] != 0) {
                    return ConfigError.Overflow;
                }

                value = add_ov[0];
            },
            else => return ConfigError.InvalidNumber,
        }
    }

    return value;
}

const true_value = "true";
const false_value = "false";

fn checkBoolValue(line: []const u8, start: usize, end: usize, bool_str: []const u8) bool {
    const value_len = end - start;

    if (value_len != bool_str.len) {
        return false;
    }

    for (start..end, bool_str) |i, c| {
        if (line[i] != c) {
            return false;
        }
    }

    return true;
}

/// Returns the value of `line` read as `true` or `false`.
pub fn boolValue(line: []const u8) ConfigError!bool {
    const equals_i = findEquals(line) orelse return ConfigError.MissingEquals;

    try checkLine(line, equals_i);

    const value_start_i = trimStart(line, equals_i + 1, line.len) orelse
        return ConfigError.EmptyValue;
    const value_end_i = trimEnd(line, equals_i + 1, line.len).?;

    const is_true = checkBoolValue(line, value_start_i, value_end_i + 1, true_value);
    const is_false = checkBoolValue(line, value_start_i, value_end_i + 1, false_value);

    return if (is_true) true else if (is_false) false else ConfigError.InvalidBool;
}

/// Returns `null` when the key of `line` is not `key`, otherwise `numberValue(line)`.
pub fn lookupNumber(line: []const u8, key: []const u8) ConfigError!?u32 {
    return if (!try keyMatches(line, key)) null else try numberValue(line);
}

/// Returns `lookupNumber(line, key)`, or `default` when it returns `null` or any error.
pub fn numberOr(line: []const u8, key: []const u8, default: u32) u32 {
    return lookupNumber(line, key) catch default orelse default;
}
