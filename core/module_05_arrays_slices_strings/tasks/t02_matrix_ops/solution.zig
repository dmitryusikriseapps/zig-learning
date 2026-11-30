/// Returns the 3×3 identity matrix.
pub fn identity() [3][3]i32 {
    @panic("TODO");
}

/// Returns `m` with rows and columns swapped.
pub fn transpose(m: [3][3]i32) [3][3]i32 {
    _ = m;
    @panic("TODO");
}

/// Returns the 3×2 transpose of the 2×3 matrix `m`.
pub fn transposeRect(m: [2][3]i32) [3][2]i32 {
    _ = m;
    @panic("TODO");
}

/// Returns the matrix product `a × b`.
pub fn multiply(a: [3][3]i32, b: [3][3]i32) [3][3]i32 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns the sum of the main diagonal of `m`.
pub fn trace(m: [3][3]i32) i32 {
    _ = m;
    @panic("TODO");
}

/// Returns the sum of each row of `m`.
pub fn rowSums(m: [3][3]i32) [3]i32 {
    _ = m;
    @panic("TODO");
}
