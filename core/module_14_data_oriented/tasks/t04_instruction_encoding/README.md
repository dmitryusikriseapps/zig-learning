# T04: Instruction Encoding

## Description

Decode and encode 32-bit RISC-V instruction words through a packed union of packed structs, with no manual shifting for whole fields.

## Requirements

- `Opcode` is a non-exhaustive `enum(u7)` with `load = 0b0000011`, `op_imm = 0b0010011`, `store = 0b0100011`, `op = 0b0110011` and `_`, so every 7-bit value is a valid tag.
- `RType`, `IType` and `SType` are `packed struct(u32)` layouts whose fields go from the least significant bit:
  - `RType`: `opcode: Opcode`, `rd: u5`, `funct3: u3`, `rs1: u5`, `rs2: u5`, `funct7: u7`.
  - `IType`: `opcode: Opcode`, `rd: u5`, `funct3: u3`, `rs1: u5`, `imm: i12`.
  - `SType`: `opcode: Opcode`, `imm_low: u5`, `funct3: u3`, `rs1: u5`, `rs2: u5`, `imm_high: u7`.
- `Instruction` is `packed union(u32)` with the fields `raw: u32`, `r: RType`, `i: IType`, `s: SType`.
- `Format` is an enum with the tags `r`, `i`, `s`, `unknown`.
- `decode(word: u32) Instruction` and `encode(instruction: Instruction) u32` convert with `@bitCast`.
- `formatOf(word: u32) Format` returns `r` for `op`, `i` for `op_imm` and `load`, `s` for `store`, and `unknown` for any other opcode.
- `destination(word: u32) ?u5` returns the `rd` field of an R-type or I-type word, or `null` for S-type and unknown words.
- `immediate(word: u32) ?i32` returns the sign-extended immediate:
  - For an I-type word it is the `imm` field.
  - For an S-type word it is the 12-bit value with `imm_high` as bits 5–11 and `imm_low` as bits 0–4, read as signed.
  - Any other format returns `null`.
- `makeAddi(rd: u5, rs1: u5, imm: i12) u32` returns `addi rd, rs1, imm`: I-type, opcode `op_imm`, `funct3 = 0`.
- `makeAdd(rd: u5, rs1: u5, rs2: u5) u32` returns `add rd, rs1, rs2`: R-type, opcode `op`, `funct3 = 0`, `funct7 = 0`.
- `makeStoreWord(rs1: u5, rs2: u5, offset: i12) u32` returns `sw rs2, offset(rs1)`: S-type, opcode `store`, `funct3 = 0b010`, with `offset` split as `immediate` reads it.
- Unknown opcodes never trigger Illegal Behavior.

## Docs

- [packed union](https://ziglang.org/documentation/0.17.1/#packed-union)
- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [Non-exhaustive enum](https://ziglang.org/documentation/0.17.1/#Non-exhaustive-enum)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [@bitOffsetOf](https://ziglang.org/documentation/0.17.1/#bitOffsetOf)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)
- [@truncate](https://ziglang.org/documentation/0.17.1/#truncate)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)

## Done When

- `zig build test -Dmodule=14 -Dtask=04` passes.
