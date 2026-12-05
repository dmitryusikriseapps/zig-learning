/// Returns the value of the Roman digit `c`, or `0` for any other byte.
pub fn romanDigitValue(c: u8) u16 {
    return switch (c) {
        'I' => 1,
        'V' => 5,
        'X' => 10,
        'L' => 50,
        'C' => 100,
        'D' => 500,
        'M' => 1000,
        else => 0,
    };
}

/// Returns the value of the canonical Roman numeral `text`. Callers guarantee `text` is canonical.
pub fn romanToInt(text: []const u8) u16 {
    var last = romanDigitValue(text[text.len - 1]);
    var int: u16 = 0;

    for (text, 0..) |_, i| {
        const cur = romanDigitValue(text[text.len - i - 1]);

        if (cur < last) {
            int -= cur;
        } else {
            int += cur;
        }

        last = cur;
    }

    return int;
}

/// Returns the length of the canonical Roman numeral for `value`. Callers guarantee `1 <= value <= 3999`.
pub fn romanLength(value: u16) usize {
    if (value < 1 or value > 3999) unreachable;

    var total: usize = 0;
    var value_copy = value;

    while (value_copy > 0) {
        const v = value_copy % 10;
        
        total += switch (v) {
            0 => 0,
            1...3 => v,
            4, 9 => 2,
            5...8 => v - 4,
            else => unreachable,
        };
        
        value_copy /= 10;
    }

    return total;
}

/// Returns whether `text` is the canonical Roman numeral of a value in `1...3999`.
pub fn isCanonicalRoman(text: []const u8) bool {
    _ = text;
    @panic("TODO");
}
