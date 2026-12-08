/// Errors returned while parsing decimal numbers.
pub const ParseError = error{ Empty, InvalidCharacter, Overflow };

const max_value: u16 = 65535;

/// Returns the value of the decimal digit `c`, or `error.InvalidCharacter`.
pub fn parseDigit(c: u8) error{InvalidCharacter}!u4 {
    return switch (c) {
        '0'...'9' => @intCast(c - '0'),
        else => error.InvalidCharacter,
    };
}

/// Returns the value of `text` read as unsigned decimal digits.
pub fn parseU16(text: []const u8) ParseError!u16 {
    if (text.len == 0) {
        return ParseError.Empty;
    }

    var res: u16 = 0;

    for (text) |c| {
        const ov_mul = @mulWithOverflow(res, 10);

        if (ov_mul[1] != 0) {
            return ParseError.Overflow;
        }

        const parsed_digit = try parseDigit(c);
        const ov_add = @addWithOverflow(ov_mul[0], parsed_digit);

        if (ov_add[1] != 0) {
            return ParseError.Overflow;
        }

        res = ov_add[0];
    }

    return res;
}

/// Returns `parseU16(a) + parseU16(b)`, or `error.Overflow` when the sum exceeds `65535`.
pub fn addDecimal(a: []const u8, b: []const u8) ParseError!u16 {
    const parsed_a = try parseU16(a);
    const parsed_b = try parseU16(b);
    const sum = @addWithOverflow(parsed_a, parsed_b);

    return if (sum[1] != 0) ParseError.Overflow else sum[0];
}
