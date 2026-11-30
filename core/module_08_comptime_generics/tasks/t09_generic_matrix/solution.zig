/// Returns a `rows` x `cols` matrix of `T`, stored row by row.
pub fn Matrix(comptime T: type, comptime rows: usize, comptime cols: usize) type {
    return struct {
        const Self = @This();

        data: [rows][cols]T,

        /// Returns the identity matrix. Requires `rows == cols`.
        pub fn identity() Self {
            @panic("TODO");
        }

        /// Returns the element at `row`, `col`.
        pub fn get(self: Self, row: usize, col: usize) T {
            _ = self;
            _ = row;
            _ = col;
            @panic("TODO");
        }

        /// Replaces the element at `row`, `col`.
        pub fn set(self: *Self, row: usize, col: usize, value: T) void {
            _ = self;
            _ = row;
            _ = col;
            _ = value;
            @panic("TODO");
        }

        /// Returns the element-wise sum.
        pub fn add(self: Self, other: Self) Self {
            _ = self;
            _ = other;
            @panic("TODO");
        }

        /// Returns every element multiplied by `factor`.
        pub fn scale(self: Self, factor: T) Self {
            _ = self;
            _ = factor;
            @panic("TODO");
        }

        /// Returns the transposed matrix.
        pub fn transpose(self: Self) Matrix(T, cols, rows) {
            _ = self;
            @panic("TODO");
        }

        /// Returns the matrix product `self * other`.
        pub fn multiply(self: Self, comptime n: usize, other: Matrix(T, cols, n)) Matrix(T, rows, n) {
            _ = self;
            _ = other;
            @panic("TODO");
        }
    };
}
