const std = @import("std");

/// Byte sizes of C integer types and of a pointer.
pub const CSizes = struct {
    short: usize,
    int: usize,
    long: usize,
    long_long: usize,
    pointer: usize,
};

/// Returns the sizes of C `short`, `int`, `long`, `long long` and of a pointer on the compilation target.
pub fn hostSizes() CSizes {
    @panic("TODO");
}

/// Returns `value` as a `c_int`, or `error.Overflow` when it does not fit.
pub fn toCInt(value: i64) error{Overflow}!c_int {
    _ = value;
    @panic("TODO");
}

/// Returns `value` as a `c_ulong`, or `error.Overflow` when it is negative or too large.
pub fn toCULong(value: i128) error{Overflow}!c_ulong {
    _ = value;
    @panic("TODO");
}

/// Returns whether `value` fits in a C `long` on `target`; `false` without a C ABI.
pub fn fitsInCLong(target: *const std.Target, value: i64) bool {
    _ = target;
    _ = value;
    @panic("TODO");
}

/// Returns the value of a C `char` holding `byte` after promotion to `int` on `target`,
/// or `null` without a C ABI.
pub fn charPromotion(target: *const std.Target, byte: u8) ?c_int {
    _ = target;
    _ = byte;
    @panic("TODO");
}

/// Returns the value of a C `char` holding `byte` after promotion to `int` on the compilation target.
pub fn hostCharPromotion(byte: u8) c_int {
    _ = byte;
    @panic("TODO");
}
