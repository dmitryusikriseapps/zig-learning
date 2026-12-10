const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

const Parse = error{ InvalidCharacter, Overflow };
const Lookup = error{ NotFound, Overflow };

test "describe writes the name and the code" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.describe(error.NotFound, &out.writer);
    var buffer: [64]u8 = undefined;
    const expected = try std.fmt.bufPrint(&buffer, "error.NotFound (code {d})", .{@intFromError(error.NotFound)});
    try std.testing.expectEqualStrings(expected, out.written());
}

test "describe reports write failures" {
    var out: std.Io.Writer = .failing;
    try std.testing.expectError(error.WriteFailed, solution.describe(error.Overflow, &out));
}

test "error values are global" {
    const parse_overflow: Parse = error.Overflow;
    const lookup_overflow: Lookup = error.Overflow;
    try std.testing.expectEqual(@intFromError(parse_overflow), @intFromError(lookup_overflow));
    var a: std.Io.Writer.Allocating = .init(gpa);
    defer a.deinit();
    var b: std.Io.Writer.Allocating = .init(gpa);
    defer b.deinit();
    try solution.describe(parse_overflow, &a.writer);
    try solution.describe(lookup_overflow, &b.writer);
    try std.testing.expectEqualStrings(a.written(), b.written());
}

test "narrow keeps members of the error set" {
    const err: anyerror = error.Overflow;
    const narrowed = solution.narrow(Parse, err);
    try std.testing.expectEqual(?Parse, @TypeOf(narrowed));
    try std.testing.expectEqual(@as(?Parse, error.Overflow), narrowed);
    try std.testing.expectEqual(@as(?Parse, error.InvalidCharacter), solution.narrow(Parse, error.InvalidCharacter));
    try std.testing.expectEqual(@as(?Lookup, error.NotFound), solution.narrow(Lookup, error.NotFound));
}

test "narrow returns null for other errors" {
    try std.testing.expectEqual(@as(?Parse, null), solution.narrow(Parse, error.NotFound));
    try std.testing.expectEqual(@as(?Lookup, null), solution.narrow(Lookup, error.InvalidCharacter));
    try std.testing.expectEqual(@as(?error{Single}, null), solution.narrow(error{Single}, error.OutOfMemory));
}

test "fromCode finds members by code" {
    try std.testing.expectEqual(@as(?Parse, error.InvalidCharacter), solution.fromCode(Parse, @intFromError(error.InvalidCharacter)));
    try std.testing.expectEqual(@as(?Lookup, error.Overflow), solution.fromCode(Lookup, @intFromError(error.Overflow)));
}

test "fromCode returns null for codes outside the set" {
    try std.testing.expectEqual(@as(?Parse, null), solution.fromCode(Parse, @intFromError(error.NotFound)));
    try std.testing.expectEqual(@as(?Parse, null), solution.fromCode(Parse, 0));
    try std.testing.expectEqual(@as(?Parse, null), solution.fromCode(Parse, std.math.maxInt(u16)));
}

fn failDeep() error{Boom}!void {
    return error.Boom;
}

fn failMid() error{Boom}!void {
    try failDeep();
}

fn failTop() anyerror!void {
    try failMid();
}

fn failRecursive(n: u32) error{Boom}!void {
    if (n == 0) return error.Boom;
    try failRecursive(n - 1);
}

fn failForty() anyerror!void {
    return failRecursive(39);
}

fn failAfterCatch() anyerror!void {
    failMid() catch return error.Wrapped;
}

fn succeed() anyerror!void {}

fn requireTraces() !void {
    if (@errorReturnTrace() == null) return error.SkipZigTest;
}

test "traceDepth counts the functions that returned the error" {
    try requireTraces();
    try std.testing.expectEqual(@as(?usize, 1), solution.traceDepth(failDeep));
    try std.testing.expectEqual(@as(?usize, 3), solution.traceDepth(failTop));
    try std.testing.expectEqual(@as(?usize, 3), solution.traceDepth(failTop));
    try std.testing.expectEqual(@as(?usize, 3), solution.traceDepth(failAfterCatch));
}

test "traceDepth only counts the new entries" {
    try requireTraces();
    failMid() catch {
        try std.testing.expectEqual(@as(?usize, 3), solution.traceDepth(failTop));
        return;
    };
    return error.TestUnexpectedResult;
}

test "traceDepth counts beyond the stored addresses" {
    try requireTraces();
    try std.testing.expectEqual(@as(?usize, 41), solution.traceDepth(failForty));
}

test "traceDepth returns null on success" {
    try std.testing.expectEqual(@as(?usize, null), solution.traceDepth(succeed));
}

test "traceDepth returns null without traces" {
    if (@errorReturnTrace() != null) return error.SkipZigTest;
    try std.testing.expectEqual(@as(?usize, null), solution.traceDepth(failTop));
}

test "writeTrace writes the frames innermost first" {
    try requireTraces();
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expect(try solution.writeTrace(failTop, &out.writer));
    const text = out.written();
    const deep = std.mem.find(u8, text, " in failDeep (") orelse return error.TestExpectedFrame;
    const mid = std.mem.find(u8, text, " in failMid (") orelse return error.TestExpectedFrame;
    const top = std.mem.find(u8, text, " in failTop (") orelse return error.TestExpectedFrame;
    try std.testing.expect(deep < mid and mid < top);
    try std.testing.expect(std.mem.find(u8, text, "solution_test.zig:") != null);
    try std.testing.expect(std.mem.find(u8, text, "\x1b[") == null);
}

test "writeTrace writes nothing on success" {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expect(!try solution.writeTrace(succeed, &out.writer));
    try std.testing.expectEqualStrings("", out.written());
}

test "writeTrace writes nothing without traces" {
    if (@errorReturnTrace() != null) return error.SkipZigTest;
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expect(!try solution.writeTrace(failTop, &out.writer));
    try std.testing.expectEqualStrings("", out.written());
}

test "writeTrace reports write failures" {
    try requireTraces();
    var out: std.Io.Writer = .failing;
    try std.testing.expectError(error.WriteFailed, solution.writeTrace(failTop, &out));
}
