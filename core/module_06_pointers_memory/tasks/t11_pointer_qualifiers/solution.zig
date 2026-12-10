const std = @import("std");

/// A key-value pair stored in a caller-owned table.
pub const Entry = struct {
    key: u32,
    value: i32,
};

/// Returns a pointer to the first entry with `key`, or `null`.
pub fn findEntry(entries: []const Entry, key: u32) ?*const Entry {
    _ = entries;
    _ = key;
    @panic("TODO");
}

/// Returns a mutable pointer to the first entry with `key`, or `null`, reusing `findEntry`.
pub fn findEntryMut(entries: []Entry, key: u32) ?*Entry {
    _ = entries;
    _ = key;
    @panic("TODO");
}

/// Returns the part of `text` without leading and trailing spaces, as a mutable slice of `text`.
pub fn trimSpacesMut(text: []u8) []u8 {
    _ = text;
    @panic("TODO");
}

/// Returns the address of `ptr` with `tag` stored in its two lowest bits.
pub fn tagPointer(ptr: *u32, tag: u2) usize {
    _ = ptr;
    _ = tag;
    @panic("TODO");
}

/// Returns the pointer stored in `tagged`, without its tag.
pub fn untagPointer(tagged: usize) *u32 {
    _ = tagged;
    @panic("TODO");
}

/// Returns the tag stored in `tagged`.
pub fn tagOf(tagged: usize) u2 {
    _ = tagged;
    @panic("TODO");
}

/// Index of the status register in a register block.
pub const status_index = 0;
/// Index of the data register in a register block.
pub const data_index = 1;
/// Index of the control register in a register block.
pub const control_index = 2;
/// Index of the transmitted-bytes counter register in a register block.
pub const count_index = 3;

/// Status bit: the device accepts a byte.
pub const ready_bit: u32 = 0b01;
/// Status bit: the device has failed.
pub const error_bit: u32 = 0b10;
/// Control bit: the device is enabled.
pub const enable_bit: u32 = 0b01;

/// Sets the bits of `mask` in the register `reg` points to, keeping the other bits.
pub fn setBits(reg: *volatile u32, mask: u32) void {
    _ = reg;
    _ = mask;
    @panic("TODO");
}

/// Reads the status register up to `max_polls` times and returns whether `ready_bit` was set.
pub fn waitReady(status: *const volatile u32, max_polls: usize) bool {
    _ = status;
    _ = max_polls;
    @panic("TODO");
}

/// Writes `bytes` one by one into the data register of the device at `regs`.
pub fn transmit(regs: [*]volatile u32, bytes: []const u8) error{ Disabled, DeviceError, Busy }!void {
    _ = regs;
    _ = bytes;
    @panic("TODO");
}

/// Returns `ptr` as a pointer that may hold address zero; `null` becomes address zero.
pub fn fromOptional(ptr: ?*const u32) *allowzero const u32 {
    _ = ptr;
    @panic("TODO");
}

/// Returns `ptr` as an optional pointer; address zero becomes `null`.
pub fn toOptional(ptr: *allowzero const u32) ?*const u32 {
    _ = ptr;
    @panic("TODO");
}
