/// An axis-aligned rectangle; `(x, y)` is the top-left corner and `y` grows downward.
pub const Rect = struct {
    x: i32,
    y: i32,
    width: u32,
    height: u32,

    /// Returns `width * height`.
    pub fn area(self: Rect) u64 {
        return @as(u64, self.width) * self.height;
    }

    /// Returns whether `x <= px < x + width` and `y <= py < y + height`.
    pub fn contains(self: Rect, px: i32, py: i32) bool {
        return px >= self.x and
            px < @as(i64, self.x) + self.width and
            py >= self.y and
            py < @as(i64, self.y) + self.height;
    }

    /// Returns whether `self` and `other` share at least one point.
    pub fn intersects(self: Rect, other: Rect) bool {
        if (self.width == 0 or self.height == 0 or other.width == 0 or other.height == 0) {
            return false;
        }

        return self.x < @as(i64, other.x) + other.width and
            @as(i64, self.x) + self.width > other.x and
            self.y < @as(i64, other.y) + other.height and
            @as(i64, self.y) + self.height > other.y;
    }

    /// Moves the rectangle by `(dx, dy)`.
    pub fn translate(self: *Rect, dx: i32, dy: i32) void {
        self.x += dx;
        self.y += dy;
    }

    /// Moves every edge outward by `amount`.
    pub fn grow(self: *Rect, amount: u16) void {
        self.x -= amount;
        self.y -= amount;
        self.width += 2 * @as(u32, amount);
        self.height += 2 * @as(u32, amount);
    }

    /// Returns a rectangle with the same corner and both sizes multiplied by `factor`.
    pub fn scaled(self: Rect, factor: u16) Rect {
        return .{
            .x = self.x,
            .y = self.y,
            .width = self.width * factor,
            .height = self.height * factor,
        };
    }
};
