/// Text being read.
pub var input: []const u8 = "";

/// Index of the next unread byte of `input`.
pub var position: usize = 0;

/// Sets `input` to `text` and `position` to `0`.
pub fn start(text: []const u8) void {
    _ = text;
    @panic("TODO");
}

/// Returns the next unread byte and advances, or `null` at the end of `input`.
pub fn nextByte() ?u8 {
    @panic("TODO");
}

/// Returns the next unread byte without advancing, or `null` at the end of `input`.
pub fn peekByte() ?u8 {
    @panic("TODO");
}

/// Returns the next digit and advances, `null` at the end of `input`,
/// or `error.InvalidCharacter` without advancing when the next byte is not a digit.
pub fn nextDigit() error{InvalidCharacter}!?u4 {
    @panic("TODO");
}

/// Returns the sum of every remaining digit.
pub fn sumDigits() error{InvalidCharacter}!u32 {
    @panic("TODO");
}

/// Reads every remaining byte and returns how many equal `needle`.
pub fn countRemaining(needle: u8) usize {
    _ = needle;
    @panic("TODO");
}

/// Advances past every space and returns the next unread byte without consuming it,
/// or `null` when only spaces remain.
pub fn skipSpaces() ?u8 {
    @panic("TODO");
}
