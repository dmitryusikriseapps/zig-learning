/// The kinds of `Shape`.
pub const Kind = enum {
    circle,
    rectangle,
    triangle,
};

/// A rectangle given by its sizes.
pub const Rectangle = struct {
    width: f64,
    height: f64,
};

/// A triangle given by its side lengths.
pub const Triangle = struct {
    a: f64,
    b: f64,
    c: f64,
};

/// A circle, rectangle or triangle.
pub const Shape = union(Kind) {
    /// The radius.
    circle: f64,
    rectangle: Rectangle,
    triangle: Triangle,

    /// Returns the active tag.
    pub fn kind(self: Shape) Kind {
        _ = self;
        @panic("TODO");
    }

    /// Returns the area.
    pub fn area(self: Shape) f64 {
        _ = self;
        @panic("TODO");
    }

    /// Returns the perimeter.
    pub fn perimeter(self: Shape) f64 {
        _ = self;
        @panic("TODO");
    }

    /// Returns a shape of the same kind with every length multiplied by `factor`.
    pub fn scaled(self: Shape, factor: f64) Shape {
        _ = self;
        _ = factor;
        @panic("TODO");
    }
};

/// Returns the sum of all areas.
pub fn totalArea(shapes: []const Shape) f64 {
    _ = shapes;
    @panic("TODO");
}

/// Returns the shape with the greatest area, the first one on ties, or `null` for an empty slice.
pub fn largest(shapes: []const Shape) ?Shape {
    _ = shapes;
    @panic("TODO");
}
