/// Returns the letter grade for `score`, or `'?'` for scores above `100`.
pub fn letterGrade(score: u7) u8 {
    return switch (score) {
        90...100 => 'A',
        80...89 => 'B',
        70...79 => 'C',
        60...69 => 'D',
        0...59 => 'F',
        else => '?',
    };
}

/// Returns `'d'`, `'l'`, `'u'`, `'s'` or `'o'` for digits, lowercase letters, uppercase letters, whitespace and other bytes.
pub fn charClass(c: u8) u8 {
    return switch (c) {
        '0', '1', '2', '3', '4', '5', '6', '7', '8', '9' => 'd',
        'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z' => 'l',
        'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z' => 'u',
        ' ', '\t', '\n', '\r' => 's',
        else => 'o',
    };
}

/// Returns the number of days in `month`, or `0` for an invalid month.
pub fn daysInMonth(month: u4, leap: bool) u5 {
    return switch (month) {
        1, 3, 5, 7, 8, 10, 12 => 31,
        4, 6, 9, 11 => 30,
        2 => if (leap) 29 else 28,
        else => 0,
    };
}

/// Returns whether `c` is an ASCII vowel in either case.
pub fn isVowel(c: u8) bool {
    return switch (c) {
        'A', 'a', 'E', 'e', 'I', 'i', 'O', 'o', 'U', 'u' => true,
        else => false,
    };
}
