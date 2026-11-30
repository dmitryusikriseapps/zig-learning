/// Returns `n * n`, read from a comptime-built table.
pub fn squareOf(n: u8) u16 {
    _ = n;
    @panic("TODO");
}

/// Returns the number of `1` bits in `byte`, read from a comptime-built table.
pub fn bitsSet(byte: u8) u4 {
    _ = byte;
    @panic("TODO");
}

/// Returns the `n`-th Fibonacci number, read from a comptime-built table. Callers guarantee `n <= 93`.
pub fn fibonacci(n: u7) u64 {
    _ = n;
    @panic("TODO");
}

/// Returns the CRC-8 (polynomial `0x07`, initial value `0`) of `data`, using a comptime-built table.
pub fn crc8(data: []const u8) u8 {
    _ = data;
    @panic("TODO");
}
