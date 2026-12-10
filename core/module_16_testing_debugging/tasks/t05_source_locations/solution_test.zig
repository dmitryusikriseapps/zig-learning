const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const SourceLocation = std.lang.SourceLocation;

const sample: SourceLocation = .{
    .module = "app",
    .file = "src/parser.zig",
    .fn_name = "parseNumber",
    .line = 42,
    .column = 9,
};

test "formatLocation writes file, line, column and function" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.formatLocation(sample, &out.writer);
    try std.testing.expectEqualStrings("src/parser.zig:42:9 in parseNumber", out.written());
}

test "formatLocation works with @src" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    const src = @src();
    try solution.formatLocation(src, &out.writer);
    var buffer: [128]u8 = undefined;
    const expected = try std.fmt.bufPrint(&buffer, "solution_test.zig:{d}:{d} in test.formatLocation works with @src", .{ src.line, src.column });
    try std.testing.expectEqualStrings(expected, out.written());
}

test "formatLocation reports write failures" {
    var out: std.Io.Writer = .failing;
    try std.testing.expectError(error.WriteFailed, solution.formatLocation(sample, &out));
}

test "tag formats file and line" {
    const src = @src();
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings(try std.fmt.bufPrint(&buffer, "solution_test.zig:{d}", .{src.line}), solution.tag(src));
    try std.testing.expectEqualStrings("src/parser.zig:42", solution.tag(sample));
}

test "check passes silently" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.check(true, @src(), &out.writer);
    try std.testing.expectEqualStrings("", out.written());
}

var check_src: SourceLocation = undefined;

fn checkPositive(value: i32, out: *std.Io.Writer) error{ CheckFailed, WriteFailed }!void {
    check_src = @src();
    return solution.check(value > 0, check_src, out);
}

test "check reports the location it was given" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.CheckFailed, solution.check(false, sample, &out.writer));
    try std.testing.expectEqualStrings("check failed at src/parser.zig:42:9 in parseNumber\n", out.written());
}

test "check reports the caller's location" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try checkPositive(1, &out.writer);
    try std.testing.expectError(error.CheckFailed, checkPositive(-1, &out.writer));
    var buffer: [128]u8 = undefined;
    const expected = try std.fmt.bufPrint(&buffer, "check failed at solution_test.zig:{d}:{d} in checkPositive\n", .{ check_src.line, check_src.column });
    try std.testing.expectEqualStrings(expected, out.written());
}

var outer_src: SourceLocation = undefined;
var inner_src: SourceLocation = undefined;
var outer_exit_src: SourceLocation = undefined;
var inner_exit_src: SourceLocation = undefined;

const TraceError = error{ TraceFull, UnbalancedExit };

fn inner(tracer: *solution.Tracer) TraceError!void {
    inner_src = @src();
    try tracer.enter(inner_src);
    inner_exit_src = @src();
    try tracer.exit(inner_exit_src);
}

fn outer(tracer: *solution.Tracer) TraceError!void {
    outer_src = @src();
    try tracer.enter(outer_src);
    try inner(tracer);
    try inner(tracer);
    outer_exit_src = @src();
    try tracer.exit(outer_exit_src);
}

test "Tracer records events with depths" {
    var tracer: solution.Tracer = .{};
    try outer(&tracer);
    try std.testing.expectEqual(@as(usize, 6), tracer.len);
    try std.testing.expectEqual(@as(usize, 0), tracer.depth);
    const kinds = [_]solution.Tracer.Kind{ .enter, .enter, .exit, .enter, .exit, .exit };
    const depths = [_]usize{ 0, 1, 1, 1, 1, 0 };
    for (tracer.events[0..tracer.len], kinds, depths) |event, kind, depth| {
        try std.testing.expectEqual(kind, event.kind);
        try std.testing.expectEqual(depth, event.depth);
    }
    try std.testing.expectEqualStrings("outer", tracer.events[0].src.fn_name);
    try std.testing.expectEqual(outer_src.line, tracer.events[0].src.line);
    try std.testing.expectEqual(inner_exit_src.line, tracer.events[4].src.line);
}

test "Tracer.dump indents by depth" {
    var tracer: solution.Tracer = .{};
    try outer(&tracer);
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try tracer.dump(&out.writer);
    var buffer: [512]u8 = undefined;
    const expected = try std.fmt.bufPrint(&buffer,
        \\> outer (solution_test.zig:{d})
        \\  > inner (solution_test.zig:{d})
        \\  < inner (solution_test.zig:{d})
        \\  > inner (solution_test.zig:{d})
        \\  < inner (solution_test.zig:{d})
        \\< outer (solution_test.zig:{d})
        \\
    , .{ outer_src.line, inner_src.line, inner_exit_src.line, inner_src.line, inner_exit_src.line, outer_exit_src.line });
    try std.testing.expectEqualStrings(expected, out.written());
}

fn recurse(tracer: *solution.Tracer, n: u32) TraceError!void {
    try tracer.enter(@src());
    defer tracer.exit(@src()) catch unreachable;
    if (n > 0) try recurse(tracer, n - 1);
}

test "Tracer works with defer" {
    var tracer: solution.Tracer = .{};
    try recurse(&tracer, 3);
    try std.testing.expectEqual(@as(usize, 8), tracer.len);
    try std.testing.expectEqual(@as(usize, 3), tracer.events[3].depth);
    try std.testing.expectEqual(@as(usize, 3), tracer.events[4].depth);
    try std.testing.expectEqual(solution.Tracer.Kind.exit, tracer.events[4].kind);
    try std.testing.expectEqual(tracer.events[0].src.line + 1, tracer.events[7].src.line);
}

test "Tracer rejects unbalanced exits" {
    var tracer: solution.Tracer = .{};
    try std.testing.expectError(error.UnbalancedExit, tracer.exit(@src()));
    try tracer.enter(sample);
    try std.testing.expectError(error.UnbalancedExit, tracer.exit(@src()));
    var other_file = sample;
    other_file.file = "src/lexer.zig";
    try std.testing.expectError(error.UnbalancedExit, tracer.exit(other_file));
    try std.testing.expectEqual(@as(usize, 1), tracer.len);
    try std.testing.expectEqual(@as(usize, 1), tracer.depth);
    var later = sample;
    later.line = 50;
    try tracer.exit(later);
    try std.testing.expectEqual(@as(usize, 0), tracer.depth);
}

test "Tracer matches exits with the innermost open enter" {
    var tracer: solution.Tracer = .{};
    var first = sample;
    first.fn_name = "first";
    var second = sample;
    second.fn_name = "second";
    try tracer.enter(first);
    try tracer.enter(second);
    try tracer.exit(second);
    try tracer.enter(second);
    try std.testing.expectError(error.UnbalancedExit, tracer.exit(first));
    try tracer.exit(second);
    try tracer.exit(first);
    try std.testing.expectEqual(@as(usize, 6), tracer.len);
}

test "Tracer reports a full trace" {
    var tracer: solution.Tracer = .{};
    for (0..solution.Tracer.capacity) |_| try tracer.enter(sample);
    try std.testing.expectError(error.TraceFull, tracer.enter(sample));
    try std.testing.expectError(error.TraceFull, tracer.exit(sample));
    try std.testing.expectEqual(solution.Tracer.capacity, tracer.len);
    try std.testing.expectEqual(solution.Tracer.capacity, tracer.depth);
}
