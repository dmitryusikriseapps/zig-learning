const std = @import("std");

/// A point on an integer grid.
pub const Point = struct {
    x: i32,
    y: i32,

    /// Writes `(<x>, <y>)`.
    pub fn format(self: Point, w: *std.Io.Writer) std.Io.Writer.Error!void {
        _ = self;
        _ = w;
        @panic("TODO");
    }
};

/// A semantic version with an optional pre-release label.
pub const Version = struct {
    major: u16,
    minor: u16,
    patch: u16,
    pre: ?[]const u8 = null,

    /// Writes `<major>.<minor>.<patch>`, followed by `-<pre>` when `pre` is set.
    pub fn format(self: Version, w: *std.Io.Writer) std.Io.Writer.Error!void {
        _ = self;
        _ = w;
        @panic("TODO");
    }
};

/// A temperature in degrees Celsius or Fahrenheit.
pub const Temperature = union(enum) {
    celsius: f32,
    fahrenheit: f32,

    /// Writes the value with one decimal digit followed by ` °C` or ` °F`.
    pub fn format(self: Temperature, w: *std.Io.Writer) std.Io.Writer.Error!void {
        _ = self;
        _ = w;
        @panic("TODO");
    }
};

/// A sequence of connected points.
pub const Polyline = struct {
    points: []const Point,

    /// Writes `[`, the points separated by ` -> `, then `]`.
    pub fn format(self: Polyline, w: *std.Io.Writer) std.Io.Writer.Error!void {
        _ = self;
        _ = w;
        @panic("TODO");
    }
};

/// A labeled value in a text table.
pub const Row = struct {
    label: []const u8,
    value: u32,

    /// Writes `label` left-aligned to 10 bytes followed by `value` right-aligned to 6 bytes.
    pub fn format(self: Row, w: *std.Io.Writer) std.Io.Writer.Error!void {
        _ = self;
        _ = w;
        @panic("TODO");
    }
};
