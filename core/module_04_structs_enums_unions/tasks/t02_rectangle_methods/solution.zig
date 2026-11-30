/// An axis-aligned rectangle; `(x, y)` is the top-left corner and `y` grows downward.
pub const Rect = struct {
    x: i32,
    y: i32,
    width: u32,
    height: u32,

    /// Returns `width * height`.
    pub fn area(self: Rect) u64 {
        _ = self;
        @panic("TODO");
    }

    /// Returns whether `x <= px < x + width` and `y <= py < y + height`.
    pub fn contains(self: Rect, px: i32, py: i32) bool {
        _ = self;
        _ = px;
        _ = py;
        @panic("TODO");
    }

    /// Returns whether `self` and `other` share at least one point.
    pub fn intersects(self: Rect, other: Rect) bool {
        _ = self;
        _ = other;
        @panic("TODO");
    }

    /// Moves the rectangle by `(dx, dy)`.
    pub fn translate(self: *Rect, dx: i32, dy: i32) void {
        _ = self;
        _ = dx;
        _ = dy;
        @panic("TODO");
    }

    /// Moves every edge outward by `amount`.
    pub fn grow(self: *Rect, amount: u16) void {
        _ = self;
        _ = amount;
        @panic("TODO");
    }

    /// Returns a rectangle with the same corner and both sizes multiplied by `factor`.
    pub fn scaled(self: Rect, factor: u16) Rect {
        _ = self;
        _ = factor;
        @panic("TODO");
    }
};
