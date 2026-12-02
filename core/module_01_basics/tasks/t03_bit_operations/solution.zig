const one: u32 = 1;

fn getMask(index: u5) u32 {
    return one << index;
}

/// Returns `value` with bit `index` set to `1`.
pub fn setBit(value: u32, index: u5) u32 {
    return value | getMask(index);
}

/// Returns `value` with bit `index` set to `0`.
pub fn clearBit(value: u32, index: u5) u32 {
    return value & ~getMask(index);
}

/// Returns `value` with bit `index` flipped.
pub fn toggleBit(value: u32, index: u5) u32 {
    return value ^ getMask(index);
}

/// Returns whether bit `index` of `value` is `1`.
pub fn isBitSet(value: u32, index: u5) bool {
    return value & getMask(index) != 0;
}

/// Returns the number of `1` bits in `value`.
pub fn countOnes(value: u32) u6 {
    return @popCount(value);
}

/// Returns the index of the lowest `1` bit in `value`, or `32` when `value` is `0`.
pub fn lowestSetBit(value: u32) u6 {
    if (value == 0) {
        return 32;
    }

    return @ctz(value);
}

/// Returns the number of bits needed to represent `value`, or `0` when `value` is `0`.
pub fn bitWidth(value: u32) u6 {
    if (value == 0) {
        return 0;
    }

    return 32 - @clz(value);
}

/// Returns `value` with its upper and lower 16 bits swapped.
pub fn swapHalves(value: u32) u32 {
    const left: u32 = value << 16;
    const right: u32 = value >> 16;

    return left | right;
}
