const std = @import("std");
const solution = @import("solution.zig");

const Entry = solution.Entry;

test "findEntry returns a pointer to the first matching entry" {
    const entries = [_]Entry{
        .{ .key = 1, .value = 10 },
        .{ .key = 2, .value = 20 },
        .{ .key = 2, .value = 30 },
    };
    const found = solution.findEntry(&entries, 2).?;
    try std.testing.expect(found == &entries[1]);
    try std.testing.expectEqual(@as(i32, 20), found.value);
    try std.testing.expect(solution.findEntry(&entries, 1).? == &entries[0]);
}

test "findEntry returns null when nothing matches" {
    const entries = [_]Entry{.{ .key = 1, .value = 10 }};
    try std.testing.expectEqual(@as(?*const Entry, null), solution.findEntry(&entries, 7));
    try std.testing.expectEqual(@as(?*const Entry, null), solution.findEntry(&.{}, 1));
}

test "findEntryMut returns a pointer that writes into the table" {
    var entries = [_]Entry{
        .{ .key = 5, .value = 50 },
        .{ .key = 6, .value = 60 },
        .{ .key = 6, .value = 70 },
    };
    const found = solution.findEntryMut(&entries, 6).?;
    try std.testing.expect(found == &entries[1]);
    found.value += 1;
    try std.testing.expectEqual(@as(i32, 61), entries[1].value);
    try std.testing.expectEqual(@as(i32, 70), entries[2].value);
}

test "findEntryMut returns null when nothing matches" {
    var entries = [_]Entry{.{ .key = 5, .value = 50 }};
    try std.testing.expectEqual(@as(?*Entry, null), solution.findEntryMut(&entries, 4));
    try std.testing.expectEqual(@as(?*Entry, null), solution.findEntryMut(entries[0..0], 5));
}

test "trimSpacesMut returns a mutable view into text" {
    var text = "  hello world ".*;
    const trimmed = solution.trimSpacesMut(&text);
    try std.testing.expectEqualStrings("hello world", trimmed);
    try std.testing.expect(trimmed.ptr == @as([*]u8, text[2..].ptr));
    trimmed[0] = 'H';
    try std.testing.expectEqualStrings("  Hello world ", &text);
}

test "trimSpacesMut strips only spaces" {
    var text = "\tx \n".*;
    try std.testing.expectEqualStrings("\tx \n", solution.trimSpacesMut(&text));
    var plain = "abc".*;
    const same = solution.trimSpacesMut(&plain);
    try std.testing.expect(same.ptr == @as([*]u8, &plain));
    try std.testing.expectEqual(@as(usize, 3), same.len);
}

test "trimSpacesMut of only spaces is empty" {
    var spaces = "    ".*;
    try std.testing.expectEqual(@as(usize, 0), solution.trimSpacesMut(&spaces).len);
    var empty: [0]u8 = .{};
    try std.testing.expectEqual(@as(usize, 0), solution.trimSpacesMut(&empty).len);
}

test "tagPointer stores the tag in the two lowest bits" {
    var value: u32 = 7;
    const address = @intFromPtr(&value);
    try std.testing.expectEqual(address, solution.tagPointer(&value, 0));
    try std.testing.expectEqual(address + 1, solution.tagPointer(&value, 1));
    try std.testing.expectEqual(address + 3, solution.tagPointer(&value, 3));
}

test "untagPointer and tagOf recover the pointer and the tag" {
    var values = [_]u32{ 100, 200, 300 };
    for (&values, [_]u2{ 2, 3, 1 }) |*value, tag| {
        const tagged = solution.tagPointer(value, tag);
        try std.testing.expectEqual(tag, solution.tagOf(tagged));
        const ptr = solution.untagPointer(tagged);
        try std.testing.expect(ptr == value);
    }
}

test "untagPointer returns a pointer that writes into the variable" {
    var value: u32 = 41;
    const ptr = solution.untagPointer(solution.tagPointer(&value, 2));
    ptr.* += 1;
    try std.testing.expectEqual(@as(u32, 42), value);
    try std.testing.expectEqual(@as(u2, 0), solution.tagOf(solution.tagPointer(&value, 0)));
}

const off: u32 = 0;

fn device(status: u32, control: u32) [4]u32 {
    var regs: [4]u32 = .{ 0, 0, 0, 0 };
    regs[solution.status_index] = status;
    regs[solution.control_index] = control;
    return regs;
}

test "register layout constants" {
    try std.testing.expectEqual(0, solution.status_index);
    try std.testing.expectEqual(1, solution.data_index);
    try std.testing.expectEqual(2, solution.control_index);
    try std.testing.expectEqual(3, solution.count_index);
    try std.testing.expectEqual(@as(u32, 1), solution.ready_bit);
    try std.testing.expectEqual(@as(u32, 2), solution.error_bit);
    try std.testing.expectEqual(@as(u32, 1), solution.enable_bit);
}

test "setBits keeps the other bits" {
    var reg: u32 = 0b1000_0001;
    solution.setBits(&reg, 0b0110);
    try std.testing.expectEqual(@as(u32, 0b1000_0111), reg);
    solution.setBits(&reg, 0b0001);
    try std.testing.expectEqual(@as(u32, 0b1000_0111), reg);
    solution.setBits(&reg, 0);
    try std.testing.expectEqual(@as(u32, 0b1000_0111), reg);
}

test "setBits on a register inside a block" {
    var regs = device(off, off);
    const block: [*]volatile u32 = &regs;
    solution.setBits(&block[solution.control_index], solution.enable_bit);
    try std.testing.expectEqual(solution.enable_bit, regs[solution.control_index]);
    try std.testing.expectEqual(off, regs[solution.status_index]);
}

test "waitReady sees the ready bit" {
    var status: u32 = solution.ready_bit;
    try std.testing.expect(solution.waitReady(&status, 1));
    status = solution.ready_bit | solution.error_bit | 0x100;
    try std.testing.expect(solution.waitReady(&status, 1_000));
}

test "waitReady gives up after max_polls" {
    var status: u32 = solution.error_bit;
    try std.testing.expect(!solution.waitReady(&status, 1_000));
    status = solution.ready_bit;
    try std.testing.expect(!solution.waitReady(&status, 0));
}

test "transmit writes every byte through the data register" {
    var regs = device(solution.ready_bit, solution.enable_bit);
    try solution.transmit(&regs, "abc");
    try std.testing.expectEqual(@as(u32, 'c'), regs[solution.data_index]);
    try std.testing.expectEqual(@as(u32, 3), regs[solution.count_index]);
    try solution.transmit(&regs, "\xff");
    try std.testing.expectEqual(@as(u32, 0xFF), regs[solution.data_index]);
    try std.testing.expectEqual(@as(u32, 4), regs[solution.count_index]);
    try std.testing.expectEqual(solution.ready_bit, regs[solution.status_index]);
    try std.testing.expectEqual(solution.enable_bit, regs[solution.control_index]);
}

test "transmit of no bytes writes nothing" {
    var regs = device(off, solution.enable_bit);
    try solution.transmit(&regs, "");
    try std.testing.expectEqual(device(off, solution.enable_bit), regs);
}

test "transmit wraps the counter" {
    var regs = device(solution.ready_bit, solution.enable_bit);
    regs[solution.count_index] = std.math.maxInt(u32);
    try solution.transmit(&regs, "xy");
    try std.testing.expectEqual(@as(u32, 1), regs[solution.count_index]);
}

test "transmit fails on a disabled device without writing" {
    var regs = device(solution.ready_bit, 0b10);
    try std.testing.expectError(error.Disabled, solution.transmit(&regs, "abc"));
    try std.testing.expectEqual(device(solution.ready_bit, 0b10), regs);
    var failed = device(solution.ready_bit | solution.error_bit, off);
    try std.testing.expectError(error.Disabled, solution.transmit(&failed, ""));
}

test "transmit reports device errors before busy" {
    var regs = device(solution.error_bit, solution.enable_bit);
    try std.testing.expectError(error.DeviceError, solution.transmit(&regs, "abc"));
    try std.testing.expectEqual(device(solution.error_bit, solution.enable_bit), regs);
    regs = device(solution.ready_bit | solution.error_bit, solution.enable_bit);
    try std.testing.expectError(error.DeviceError, solution.transmit(&regs, "abc"));
    try std.testing.expectEqual(@as(u32, 0), regs[solution.count_index]);
}

test "transmit fails when the device is busy" {
    var regs = device(off, solution.enable_bit | 0b100);
    try std.testing.expectError(error.Busy, solution.transmit(&regs, "abc"));
    try std.testing.expectEqual(device(off, solution.enable_bit | 0b100), regs);
}

test "fromOptional keeps the address of a real pointer" {
    const value: u32 = 9;
    const ptr = solution.fromOptional(&value);
    try std.testing.expectEqual(@intFromPtr(&value), @intFromPtr(ptr));
    try std.testing.expectEqual(@as(u32, 9), ptr.*);
}

test "fromOptional turns null into address zero" {
    var none: ?*const u32 = null;
    _ = &none;
    try std.testing.expectEqual(@as(usize, 0), @intFromPtr(solution.fromOptional(none)));
}

test "toOptional turns address zero into null" {
    var zero: usize = 0;
    _ = &zero;
    const ptr: *allowzero const u32 = @ptrFromInt(zero);
    try std.testing.expectEqual(@as(?*const u32, null), solution.toOptional(ptr));
}

test "toOptional keeps a real pointer" {
    const value: u32 = 9;
    const result = solution.toOptional(&value).?;
    try std.testing.expect(result == &value);
}

test "fromOptional and toOptional round trip" {
    const value: u32 = 3;
    try std.testing.expect(solution.toOptional(solution.fromOptional(&value)).? == &value);
    try std.testing.expectEqual(@as(?*const u32, null), solution.toOptional(solution.fromOptional(null)));
}
