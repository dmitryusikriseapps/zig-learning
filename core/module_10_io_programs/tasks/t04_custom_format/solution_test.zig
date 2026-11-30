const std = @import("std");
const solution = @import("solution.zig");

test "Point formats as a pair" {
    try std.testing.expectFmt("(1, -2)", "{f}", .{solution.Point{ .x = 1, .y = -2 }});
    try std.testing.expectFmt("(0, 0)", "{f}", .{solution.Point{ .x = 0, .y = 0 }});
}

test "Point formats inside surrounding text" {
    const p: solution.Point = .{ .x = 3, .y = 4 };
    try std.testing.expectFmt("from (3, 4) to (3, 4).", "from {f} to {f}.", .{ p, p });
}

test "Point fails when the writer is full" {
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, w.print("{f}", .{solution.Point{ .x = 10, .y = 20 }}));
}

test "Version formats a release" {
    try std.testing.expectFmt("1.2.3", "{f}", .{solution.Version{ .major = 1, .minor = 2, .patch = 3 }});
    try std.testing.expectFmt("0.17.1", "{f}", .{solution.Version{ .major = 0, .minor = 17, .patch = 1 }});
}

test "Version formats a pre-release" {
    try std.testing.expectFmt("2.0.0-beta.1", "{f}", .{solution.Version{ .major = 2, .minor = 0, .patch = 0, .pre = "beta.1" }});
    try std.testing.expectFmt("1.0.0-", "{f}", .{solution.Version{ .major = 1, .minor = 0, .patch = 0, .pre = "" }});
}

test "Version fails when the writer is full" {
    var buffer: [5]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, w.print("{f}", .{solution.Version{ .major = 1, .minor = 2, .patch = 3, .pre = "rc" }}));
}

test "Temperature formats both units with one decimal digit" {
    try std.testing.expectFmt("21.5 °C", "{f}", .{solution.Temperature{ .celsius = 21.5 }});
    try std.testing.expectFmt("-40.0 °F", "{f}", .{solution.Temperature{ .fahrenheit = -40 }});
    try std.testing.expectFmt("0.0 °C", "{f}", .{solution.Temperature{ .celsius = 0 }});
}

test "Temperature rounds to one decimal digit" {
    try std.testing.expectFmt("98.6 °F", "{f}", .{solution.Temperature{ .fahrenheit = 98.64 }});
}

test "Temperature fails when the writer is full" {
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, w.print("{f}", .{solution.Temperature{ .celsius = 21.5 }}));
}

test "Polyline joins points with arrows" {
    const points = [_]solution.Point{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 2 }, .{ .x = -3, .y = 4 } };
    try std.testing.expectFmt("[(0, 0) -> (1, 2) -> (-3, 4)]", "{f}", .{solution.Polyline{ .points = &points }});
}

test "Polyline formats one and zero points" {
    const one = [_]solution.Point{.{ .x = 5, .y = 5 }};
    try std.testing.expectFmt("[(5, 5)]", "{f}", .{solution.Polyline{ .points = &one }});
    try std.testing.expectFmt("[]", "{f}", .{solution.Polyline{ .points = &.{} }});
}

test "Polyline fails when the writer is full" {
    const points = [_]solution.Point{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 2 } };
    var buffer: [10]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, w.print("{f}", .{solution.Polyline{ .points = &points }}));
}

test "Row pads label and value" {
    try std.testing.expectFmt("cpu           42", "{f}", .{solution.Row{ .label = "cpu", .value = 42 }});
    try std.testing.expectFmt("memory    123456", "{f}", .{solution.Row{ .label = "memory", .value = 123_456 }});
    try std.testing.expectFmt("               0", "{f}", .{solution.Row{ .label = "", .value = 0 }});
}

test "Row does not truncate long fields" {
    try std.testing.expectFmt("temperature1234567", "{f}", .{solution.Row{ .label = "temperature", .value = 1_234_567 }});
}

test "Row fails when the writer is full" {
    var buffer: [15]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, w.print("{f}", .{solution.Row{ .label = "cpu", .value = 42 }}));
}
