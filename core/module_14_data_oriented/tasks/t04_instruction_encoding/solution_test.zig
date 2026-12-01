const std = @import("std");
const solution = @import("solution.zig");

// Words produced by a RISC-V assembler.
const addi_x1_x0_minus1: u32 = 0xFFF0_0093; // addi x1, x0, -1
const addi_x5_x6_42: u32 = 0x02A3_0293; // addi x5, x6, 42
const add_x3_x1_x2: u32 = 0x0020_81B3; // add x3, x1, x2
const sub_x3_x1_x2: u32 = 0x4020_81B3; // sub x3, x1, x2
const lw_x7_8_x2: u32 = 0x0081_2383; // lw x7, 8(x2)
const sw_x5_minus4_x10: u32 = 0xFE55_2E23; // sw x5, -4(x10)
const sw_x8_100_x2: u32 = 0x0681_2223; // sw x8, 100(x2)
const lui_x1: u32 = 0x0000_10B7; // lui x1, 1

test "decode exposes every layout of the same word" {
    try std.testing.expectEqual(32, @bitSizeOf(solution.Instruction));
    try std.testing.expectEqual(7, @bitOffsetOf(solution.RType, "rd"));
    try std.testing.expectEqual(15, @bitOffsetOf(solution.RType, "rs1"));
    try std.testing.expectEqual(25, @bitOffsetOf(solution.RType, "funct7"));
    try std.testing.expectEqual(20, @bitOffsetOf(solution.IType, "imm"));
    try std.testing.expectEqual(25, @bitOffsetOf(solution.SType, "imm_high"));
    const instruction = solution.decode(add_x3_x1_x2);
    try std.testing.expectEqual(add_x3_x1_x2, instruction.raw);
    try std.testing.expectEqual(solution.Opcode.op, instruction.r.opcode);
    try std.testing.expectEqual(@as(u5, 3), instruction.r.rd);
    try std.testing.expectEqual(@as(u5, 1), instruction.r.rs1);
    try std.testing.expectEqual(@as(u5, 2), instruction.r.rs2);
    try std.testing.expectEqual(@as(u7, 0), instruction.r.funct7);
    try std.testing.expectEqual(@as(u7, 0b0100000), solution.decode(sub_x3_x1_x2).r.funct7);
}

test "decode reads signed immediates" {
    try std.testing.expectEqual(@as(i12, -1), solution.decode(addi_x1_x0_minus1).i.imm);
    try std.testing.expectEqual(@as(i12, 42), solution.decode(addi_x5_x6_42).i.imm);
}

test "decode keeps unknown opcodes" {
    const instruction = solution.decode(lui_x1);
    try std.testing.expectEqual(@as(u7, 0b0110111), @backingInt(instruction.r.opcode));
}

test "encode returns the original word" {
    for ([_]u32{ addi_x1_x0_minus1, add_x3_x1_x2, sw_x5_minus4_x10, lui_x1, 0 }) |word| {
        try std.testing.expectEqual(word, solution.encode(solution.decode(word)));
    }
    try std.testing.expectEqual(@as(u32, 0x1234_5678), solution.encode(.{ .raw = 0x1234_5678 }));
}

test "formatOf maps opcodes to layouts" {
    try std.testing.expectEqual(solution.Format.r, solution.formatOf(add_x3_x1_x2));
    try std.testing.expectEqual(solution.Format.i, solution.formatOf(addi_x5_x6_42));
    try std.testing.expectEqual(solution.Format.i, solution.formatOf(lw_x7_8_x2));
    try std.testing.expectEqual(solution.Format.s, solution.formatOf(sw_x5_minus4_x10));
    try std.testing.expectEqual(solution.Format.unknown, solution.formatOf(lui_x1));
    try std.testing.expectEqual(solution.Format.unknown, solution.formatOf(0xFFFF_FFFF));
}

test "destination reads rd only where the layout has one" {
    try std.testing.expectEqual(@as(?u5, 3), solution.destination(add_x3_x1_x2));
    try std.testing.expectEqual(@as(?u5, 1), solution.destination(addi_x1_x0_minus1));
    try std.testing.expectEqual(@as(?u5, 7), solution.destination(lw_x7_8_x2));
    try std.testing.expectEqual(@as(?u5, null), solution.destination(sw_x5_minus4_x10));
    try std.testing.expectEqual(@as(?u5, null), solution.destination(lui_x1));
}

test "immediate reads I-type and S-type immediates" {
    try std.testing.expectEqual(@as(?i32, -1), solution.immediate(addi_x1_x0_minus1));
    try std.testing.expectEqual(@as(?i32, 42), solution.immediate(addi_x5_x6_42));
    try std.testing.expectEqual(@as(?i32, 8), solution.immediate(lw_x7_8_x2));
    try std.testing.expectEqual(@as(?i32, -4), solution.immediate(sw_x5_minus4_x10));
    try std.testing.expectEqual(@as(?i32, 100), solution.immediate(sw_x8_100_x2));
}

test "immediate returns null for other formats" {
    try std.testing.expectEqual(@as(?i32, null), solution.immediate(add_x3_x1_x2));
    try std.testing.expectEqual(@as(?i32, null), solution.immediate(lui_x1));
}

test "makeAddi and makeAdd produce assembler output" {
    try std.testing.expectEqual(addi_x1_x0_minus1, solution.makeAddi(1, 0, -1));
    try std.testing.expectEqual(addi_x5_x6_42, solution.makeAddi(5, 6, 42));
    try std.testing.expectEqual(add_x3_x1_x2, solution.makeAdd(3, 1, 2));
}

test "makeStoreWord splits the offset" {
    try std.testing.expectEqual(sw_x5_minus4_x10, solution.makeStoreWord(10, 5, -4));
    try std.testing.expectEqual(sw_x8_100_x2, solution.makeStoreWord(2, 8, 100));
}

test "makeStoreWord round-trips every offset boundary" {
    for ([_]i12{ -2048, -1, 0, 31, 32, 2047 }) |offset| {
        const word = solution.makeStoreWord(3, 4, offset);
        try std.testing.expectEqual(@as(?i32, offset), solution.immediate(word));
        try std.testing.expectEqual(solution.Format.s, solution.formatOf(word));
    }
}
