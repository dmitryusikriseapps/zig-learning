/// A 2D point with integer coordinates.
pub const Point = struct {
    x: i32 = 0,
    y: i32 = 0,

    /// Returns the point `(x, y)`.
    pub fn init(x: i32, y: i32) Point {
        return .{
            .x = x,
            .y = y,
        };
    }

    /// Returns the component-wise sum of `self` and `other`.
    pub fn add(self: Point, other: Point) Point {
        return .{
            .x = self.x + other.x,
            .y = self.y + other.y,
        };
    }

    /// Returns both components multiplied by `factor`.
    pub fn scale(self: Point, factor: i32) Point {
        return .{
            .x = self.x * factor,
            .y = self.y * factor,
        };
    }

    /// Returns whether both components are equal.
    pub fn eql(self: Point, other: Point) bool {
        return self.x == other.x and self.y == other.y;
    }

    /// Returns `|x1 - x2| + |y1 - y2|`.
    pub fn manhattanDistance(self: Point, other: Point) u64 {
        return @abs(@as(i64, self.x) - other.x) + @abs(@as(i64, self.y) - other.y);
    }
};
