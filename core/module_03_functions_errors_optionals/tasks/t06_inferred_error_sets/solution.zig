pub const ValidationError = error{ TooShort, TooLong, MissingDigit, MissingUppercase, ContainsSpace };

/// Returns `error.TooShort` for fewer than 8 bytes or `error.TooLong` for more than 64 bytes.
pub fn checkLength(password: []const u8) !void {
    return if (password.len < 8) return ValidationError.TooShort else if (password.len > 64) return ValidationError.TooLong;
}

/// Returns `error.MissingDigit` when `password` contains no decimal digit.
pub fn checkHasDigit(password: []const u8) !void {
    var has_digit = false;

    for (password) |d| {
        switch (d) {
            '0'...'9' => has_digit = true,
            else => {},
        }
    }

    if (has_digit == false) {
        return ValidationError.MissingDigit;
    }
}

/// Returns `error.MissingUppercase` when `password` contains no uppercase ASCII letter.
pub fn checkHasUppercase(password: []const u8) !void {
    var has_uppercase = false;

    for (password) |d| {
        switch (d) {
            'A'...'Z' => has_uppercase = true,
            else => {},
        }
    }

    if (has_uppercase == false) {
        return ValidationError.MissingUppercase;
    }
}

/// Returns `error.ContainsSpace` when `password` contains a space.
pub fn checkNoSpaces(password: []const u8) !void {
    for (password) |d| {
        if (d == ' ') {
            return ValidationError.ContainsSpace;
        }
    }
}

/// Runs every check in order and returns the first error.
pub fn validatePassword(password: []const u8) !void {
    try checkLength(password);
    try checkHasDigit(password);
    try checkHasUppercase(password);
    try checkNoSpaces(password);
}

/// Returns how many of the four checks fail.
pub fn countFailures(password: []const u8) u3 {
    var count: u3 = 0;

    checkLength(password) catch {
        count += 1;
    };
    checkHasDigit(password) catch {
        count += 1;
    };
    checkHasUppercase(password) catch {
        count += 1;
    };
    checkNoSpaces(password) catch {
        count += 1;
    };

    return count;
}
