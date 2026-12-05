/// Returns `'n'` for an impossible triangle, `'e'` for equilateral, `'i'` for isosceles and `'s'` for scalene.
pub fn classifyTriangle(a: u32, b: u32, c: u32) u8 {
    const impossible = blk: {
        if (a == 0 or b == 0 or c == 0) {
            break :blk true;
        }

        if (@as(u64, a) + b <= c or @as(u64, b) + c <= a or @as(u64, c) + a <= b) {
            break :blk true;
        }

        break :blk false;
    };

    if (impossible) {
        return 'n';
    }

    if (a == b and b == c) {
        return 'e';
    }

    if (a == b or b == c or c == a) {
        return 'i';
    }

    return 's';
}

/// Returns the number of whitespace-separated words in `text`.
pub fn countWords(text: []const u8) usize {
    const in_word = true;
    const between_words = false;

    var index: usize = 0;
    var count: usize = 0;

    state: switch (between_words) {
        in_word => {
            if (index == text.len) {
                break :state;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                ' ', '\t', '\n', '\r' => continue :state between_words,
                else => continue :state in_word,
            }
        },
        between_words => {
            if (index == text.len) {
                break :state;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                ' ', '\t', '\n', '\r' => continue :state between_words,
                else => {
                    count += 1;
                    continue :state in_word;
                },
            }
        },
    }

    return count;
}

/// Returns whether `text` is an optional `'-'`, digits, and an optional `'.'` followed by digits.
pub fn isDecimalNumber(text: []const u8) bool {
    const sign_or_digit = 0;
    const digit_after_sign = 1;
    const int_digits = 2;
    const digit_after_dot = 3;
    const frac_digits = 4;

    var index: usize = 0;

    return state: switch (@as(u8, sign_or_digit)) {
        sign_or_digit => {
            if (index == text.len) {
                break :state false;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '-' => continue :state digit_after_sign,
                '0'...'9' => continue :state int_digits,
                else => break :state false,
            }
        },
        digit_after_sign => {
            if (index == text.len) {
                break :state false;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :state int_digits,
                else => break :state false,
            }
        },
        int_digits => {
            if (index == text.len) {
                break :state true;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :state int_digits,
                '.' => continue :state digit_after_dot,
                else => break :state false,
            }
        },
        digit_after_dot => {
            if (index == text.len) {
                break :state false;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :state frac_digits,
                else => break :state false,
            }
        },
        frac_digits => {
            if (index == text.len) {
                break :state true;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :state frac_digits,
                else => break :state false,
            }
        },
        else => break :state false,
    };
}
