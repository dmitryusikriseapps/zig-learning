/// Returns `error.TooShort` for fewer than 8 bytes or `error.TooLong` for more than 64 bytes.
pub fn checkLength(password: []const u8) !void {
    _ = password;
    @panic("TODO");
}

/// Returns `error.MissingDigit` when `password` contains no decimal digit.
pub fn checkHasDigit(password: []const u8) !void {
    _ = password;
    @panic("TODO");
}

/// Returns `error.MissingUppercase` when `password` contains no uppercase ASCII letter.
pub fn checkHasUppercase(password: []const u8) !void {
    _ = password;
    @panic("TODO");
}

/// Returns `error.ContainsSpace` when `password` contains a space.
pub fn checkNoSpaces(password: []const u8) !void {
    _ = password;
    @panic("TODO");
}

/// Runs every check in order and returns the first error.
pub fn validatePassword(password: []const u8) !void {
    _ = password;
    @panic("TODO");
}

/// Returns how many of the four checks fail.
pub fn countFailures(password: []const u8) u3 {
    _ = password;
    @panic("TODO");
}
