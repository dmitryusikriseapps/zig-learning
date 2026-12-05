/// Returns `'n'` for an impossible triangle, `'e'` for equilateral, `'i'` for isosceles and `'s'` for scalene.
pub fn classifyTriangle(a: u32, b: u32, c: u32) u8 {
    const impossible = blk: {
        if (a == 0 or b == 0 or c == 0) {
            break :blk true;
        }

        if ((@as(u64, a) + b <= c) or (@as(u64, b) + c <= a) or (@as(u64, c) + a <= b)) {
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
    var index: usize = 0;
    var count: usize = 0;

    outer: switch (false) {
        true => {
            if (index == text.len) {
                break :outer;
            }

            const byte: u8 = text[index];
            index += 1;

            switch (byte) {
                ' ', '\t', '\n', '\r' => continue :outer false,
                else => continue :outer true,
            }
        },
        false => {
            if (index == text.len) {
                break :outer;
            }

            const byte: u8 = text[index];
            index += 1;

            switch (byte) {
                ' ', '\t', '\n', '\r' => continue :outer false,
                else => {
                    count += 1;
                    continue :outer true;
                },
            }
        },
    }

    return count;
}

/// Returns whether `text` is an optional `'-'`, digits, and an optional `'.'` followed by digits.
pub fn isDecimalNumber(text: []const u8) bool {
    var index: usize = 0;

    return outer: switch (@as(u8, 0)) {
        0 => {
            if (index == text.len) {
                break :outer false;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '-' => continue :outer 1,
                '0'...'9' => continue :outer 2,
                else => break :outer false,
            }
        },
        1 => {
            if (index == text.len) {
                break :outer false;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :outer 2,
                else => break :outer false,
            }
        },
        2 => {
            if (index == text.len) {
                break :outer true;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :outer 2,
                '.' => continue :outer 3,
                else => break :outer false,
            }
        },
        3 => {
            if (index == text.len) {
                break :outer false;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :outer 4,
                else => break :outer false,
            }
        },
        4 => {
            if (index == text.len) {
                break :outer true;
            }

            const byte = text[index];
            index += 1;

            switch (byte) {
                '0'...'9' => continue :outer 4,
                else => break :outer false,
            }
        },
        else => break :outer false,
    };
}
