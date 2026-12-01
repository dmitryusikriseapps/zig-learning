/// The 7-bit major opcodes this decoder knows. Other values are kept as unnamed tags.
pub const Opcode = enum(u7) {
    load = 0b0000011,
    op_imm = 0b0010011,
    store = 0b0100011,
    op = 0b0110011,
    _,
};

/// Register-register instruction layout.
pub const RType = packed struct(u32) {
    opcode: Opcode,
    rd: u5,
    funct3: u3,
    rs1: u5,
    rs2: u5,
    funct7: u7,
};

/// Register-immediate and load instruction layout.
pub const IType = packed struct(u32) {
    opcode: Opcode,
    rd: u5,
    funct3: u3,
    rs1: u5,
    imm: i12,
};

/// Store instruction layout; the immediate is split into two fields.
pub const SType = packed struct(u32) {
    opcode: Opcode,
    imm_low: u5,
    funct3: u3,
    rs1: u5,
    rs2: u5,
    imm_high: u7,
};

/// One 32-bit instruction word viewed through every layout.
pub const Instruction = packed union(u32) {
    raw: u32,
    r: RType,
    i: IType,
    s: SType,
};

/// The layout an opcode uses.
pub const Format = enum { r, i, s, unknown };

/// Returns `word` as an `Instruction`.
pub fn decode(word: u32) Instruction {
    _ = word;
    @panic("TODO");
}

/// Returns the 32-bit word of `instruction`.
pub fn encode(instruction: Instruction) u32 {
    _ = instruction;
    @panic("TODO");
}

/// Returns the layout of `word` based on its opcode.
pub fn formatOf(word: u32) Format {
    _ = word;
    @panic("TODO");
}

/// Returns the destination register of `word`, or `null` for stores and unknown opcodes.
pub fn destination(word: u32) ?u5 {
    _ = word;
    @panic("TODO");
}

/// Returns the sign-extended immediate of an I-type or S-type `word`, or `null` for other formats.
pub fn immediate(word: u32) ?i32 {
    _ = word;
    @panic("TODO");
}

/// Returns the word of `addi rd, rs1, imm`.
pub fn makeAddi(rd: u5, rs1: u5, imm: i12) u32 {
    _ = rd;
    _ = rs1;
    _ = imm;
    @panic("TODO");
}

/// Returns the word of `add rd, rs1, rs2`.
pub fn makeAdd(rd: u5, rs1: u5, rs2: u5) u32 {
    _ = rd;
    _ = rs1;
    _ = rs2;
    @panic("TODO");
}

/// Returns the word of `sw rs2, offset(rs1)`.
pub fn makeStoreWord(rs1: u5, rs2: u5, offset: i12) u32 {
    _ = rs1;
    _ = rs2;
    _ = offset;
    @panic("TODO");
}
