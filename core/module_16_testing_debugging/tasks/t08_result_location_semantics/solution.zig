const std = @import("std");

/// A point with integer coordinates.
pub const Point = struct {
    x: i32,
    y: i32,

    pub const origin: Point = .{ .x = 0, .y = 0 };

    /// Returns the point `(x, y)`.
    pub fn init(x: i32, y: i32) Point {
        _ = x;
        _ = y;
        @panic("TODO");
    }

    /// Exchanges `x` and `y`.
    pub fn swap(self: *Point) void {
        _ = self;
        @panic("TODO");
    }

    /// Rotates the point by 90 degrees counterclockwise around the origin: `(x, y)` becomes `(-y, x)`.
    pub fn rotate(self: *Point) void {
        _ = self;
        @panic("TODO");
    }

    /// Returns the point with both coordinates multiplied by `factor` and rounded to the nearest integer.
    pub fn scale(self: Point, factor: f32) Point {
        _ = self;
        _ = factor;
        @panic("TODO");
    }
};

/// The 2x2 matrix `[[a, b], [c, d]]`.
pub const Mat2 = struct {
    a: i32,
    b: i32,
    c: i32,
    d: i32,

    pub const identity: Mat2 = .{ .a = 1, .b = 0, .c = 0, .d = 1 };

    /// Replaces `self` with the product `self * other`; `other` may point to `self`.
    pub fn mulInPlace(self: *Mat2, other: *const Mat2) void {
        _ = self;
        _ = other;
        @panic("TODO");
    }
};

/// Reverses the order of the four bytes.
pub fn reverse4(bytes: *[4]u8) void {
    _ = bytes;
    @panic("TODO");
}

/// Returns the arithmetic mean of `values`. Callers guarantee at least one value.
pub fn mean(values: []const u32) f64 {
    _ = values;
    @panic("TODO");
}

/// The half-open range `[start, end)`; `start <= end` always holds.
pub const Range = struct {
    // TODO: these default values let `.{ .start = 5 }` break `start <= end`; replace them as described in the README.
    start: u32 = 0,
    end: u32 = 0,

    pub const empty: Range = .{};

    /// Returns the range between `a` and `b`, whichever is smaller first.
    pub fn init(a: u32, b: u32) Range {
        _ = a;
        _ = b;
        @panic("TODO");
    }

    /// Returns the number of values in the range.
    pub fn len(self: Range) u32 {
        _ = self;
        @panic("TODO");
    }
};
