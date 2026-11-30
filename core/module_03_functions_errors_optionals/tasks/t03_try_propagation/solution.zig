/// Errors returned while parsing decimal numbers.
pub const ParseError = error{ Empty, InvalidCharacter, Overflow };

/// Returns the value of the decimal digit `c`, or `error.InvalidCharacter`.
pub fn parseDigit(c: u8) error{InvalidCharacter}!u4 {
    _ = c;
    @panic("TODO");
}

/// Returns the value of `text` read as unsigned decimal digits.
pub fn parseU16(text: []const u8) ParseError!u16 {
    _ = text;
    @panic("TODO");
}

/// Returns `parseU16(a) + parseU16(b)`, or `error.Overflow` when the sum exceeds `65535`.
pub fn addDecimal(a: []const u8, b: []const u8) ParseError!u16 {
    _ = a;
    _ = b;
    @panic("TODO");
}
