/// A 2D point with integer coordinates.
pub const Point = struct {
    x: i32 = 0,
    y: i32 = 0,

    /// Returns the point `(x, y)`.
    pub fn init(x: i32, y: i32) Point {
        _ = x;
        _ = y;
        @panic("TODO");
    }

    /// Returns the component-wise sum of `self` and `other`.
    pub fn add(self: Point, other: Point) Point {
        _ = self;
        _ = other;
        @panic("TODO");
    }

    /// Returns both components multiplied by `factor`.
    pub fn scale(self: Point, factor: i32) Point {
        _ = self;
        _ = factor;
        @panic("TODO");
    }

    /// Returns whether both components are equal.
    pub fn eql(self: Point, other: Point) bool {
        _ = self;
        _ = other;
        @panic("TODO");
    }

    /// Returns `|x1 - x2| + |y1 - y2|`.
    pub fn manhattanDistance(self: Point, other: Point) u64 {
        _ = self;
        _ = other;
        @panic("TODO");
    }
};
