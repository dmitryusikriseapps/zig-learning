const math = @import("std").math;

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
        return self;
    }

    /// Returns the area.
    pub fn area(self: Shape) f64 {
        return switch (self) {
            .circle => |v| math.pi * v * v,
            .rectangle => |v| v.width * v.height,
            .triangle => |v| blk: {
                const s = (v.a + v.b + v.c) / 2;

                break :blk @sqrt(s * (s - v.a) * (s - v.b) * (s - v.c));
            },
        };
    }

    /// Returns the perimeter.
    pub fn perimeter(self: Shape) f64 {
        return switch (self) {
            .circle => |v| 2 * math.pi * v,
            .rectangle => |v| 2 * (v.width + v.height),
            .triangle => |v| v.a + v.b + v.c,
        };
    }

    /// Returns a shape of the same kind with every length multiplied by `factor`.
    pub fn scaled(self: Shape, factor: f64) Shape {
        return switch (self) {
            .circle => |v| .{
                .circle = v * factor,
            },
            .rectangle => |v| .{
                .rectangle = .{
                    .width = v.width * factor,
                    .height = v.height * factor,
                },
            },
            .triangle => |v| .{
                .triangle = .{
                    .a = v.a * factor,
                    .b = v.b * factor,
                    .c = v.c * factor,
                },
            },
        };
    }
};

/// Returns the sum of all areas.
pub fn totalArea(shapes: []const Shape) f64 {
    var area: f64 = 0;

    for (shapes) |s| {
        area += s.area();
    }

    return area;
}

/// Returns the shape with the greatest area, the first one on ties, or `null` for an empty slice.
pub fn largest(shapes: []const Shape) ?Shape {
    var max_shape: ?Shape = null;

    for (shapes) |s| {
        if (max_shape == null or s.area() > max_shape.?.area()) {
            max_shape = s;
        }
    }

    return max_shape;
}
