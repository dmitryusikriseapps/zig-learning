/// Returns `ticket + 1`; `255` is followed by `0`.
pub fn nextTicket(ticket: u8) u8 {
    _ = ticket;
    @panic("TODO");
}

/// Returns `ticket - 1`; `0` is preceded by `255`.
pub fn previousTicket(ticket: u8) u8 {
    _ = ticket;
    @panic("TODO");
}

/// Returns `-value`; the negation of `-128` is `-128`.
pub fn negate(value: i8) i8 {
    _ = value;
    @panic("TODO");
}

/// Returns `(hash XOR byte) * 16777619` modulo 2^32.
pub fn fnv1aStep(hash: u32, byte: u8) u32 {
    _ = hash;
    _ = byte;
    @panic("TODO");
}

/// Returns the 32-bit FNV-1a hash of the bytes `a`, `b`, `c`.
pub fn fnv1a3(a: u8, b: u8, c: u8) u32 {
    _ = a;
    _ = b;
    _ = c;
    @panic("TODO");
}
