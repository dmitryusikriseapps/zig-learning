const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

const Result = struct {
    aw: std.Io.Writer.Allocating,
    count: usize,

    fn deinit(self: *Result) void {
        self.aw.deinit();
    }
};

fn run(input: []const u8, mode: std.Io.Terminal.Mode, pattern: []const u8, options: solution.Options) !Result {
    var result: Result = .{ .aw = .init(gpa), .count = undefined };
    errdefer result.aw.deinit();
    var r: std.Io.Reader = .fixed(input);
    const t: std.Io.Terminal = .{ .writer = &result.aw.writer, .mode = mode };
    result.count = try solution.grep(&r, t, pattern, options);
    return result;
}

test "grep selects matching lines" {
    var result = try run("alpha\nbeta\ngamma\nalphabet", .no_color, "alpha", .{});
    defer result.deinit();
    try std.testing.expectEqual(@as(usize, 2), result.count);
    try std.testing.expectEqualStrings("alpha\nalphabet\n", result.aw.written());
}

test "grep highlights every occurrence" {
    var result = try run("one two one\nnone\nthree\n", .escape_codes, "one", .{});
    defer result.deinit();
    try std.testing.expectEqual(@as(usize, 2), result.count);
    try std.testing.expectEqualStrings(
        "\x1b[1m\x1b[31mone\x1b[0m two \x1b[1m\x1b[31mone\x1b[0m\nn\x1b[1m\x1b[31mone\x1b[0m\n",
        result.aw.written(),
    );
}

test "grep finds non-overlapping occurrences" {
    var result = try run("aaaa\n", .escape_codes, "aa", .{});
    defer result.deinit();
    try std.testing.expectEqualStrings("\x1b[1m\x1b[31maa\x1b[0m\x1b[1m\x1b[31maa\x1b[0m\n", result.aw.written());
}

test "grep ignores case and keeps the original bytes" {
    var result = try run("Error: disk\nwarning\nERROR again\n", .escape_codes, "error", .{ .ignore_case = true });
    defer result.deinit();
    try std.testing.expectEqual(@as(usize, 2), result.count);
    try std.testing.expectEqualStrings(
        "\x1b[1m\x1b[31mError\x1b[0m: disk\n\x1b[1m\x1b[31mERROR\x1b[0m again\n",
        result.aw.written(),
    );
}

test "grep writes colored line numbers" {
    var result = try run("a\nb\na b\n", .escape_codes, "b", .{ .line_numbers = true });
    defer result.deinit();
    try std.testing.expectEqualStrings(
        "\x1b[32m2\x1b[0m:\x1b[1m\x1b[31mb\x1b[0m\n\x1b[32m3\x1b[0m:a \x1b[1m\x1b[31mb\x1b[0m\n",
        result.aw.written(),
    );
}

test "grep inverts the selection without highlighting" {
    var result = try run("keep\ndrop me\n\nkeep too", .escape_codes, "drop", .{ .invert = true, .line_numbers = true });
    defer result.deinit();
    try std.testing.expectEqual(@as(usize, 3), result.count);
    try std.testing.expectEqualStrings(
        "\x1b[32m1\x1b[0m:keep\n\x1b[32m3\x1b[0m:\n\x1b[32m4\x1b[0m:keep too\n",
        result.aw.written(),
    );
}

test "grep writes plain text without colors" {
    var result = try run("x1\ny\nx2\n", .no_color, "x", .{ .line_numbers = true });
    defer result.deinit();
    try std.testing.expectEqualStrings("1:x1\n3:x2\n", result.aw.written());
}

test "grep handles empty input and no matches" {
    var empty = try run("", .escape_codes, "x", .{ .invert = true });
    defer empty.deinit();
    try std.testing.expectEqual(@as(usize, 0), empty.count);
    try std.testing.expectEqualStrings("", empty.aw.written());
    var none = try run("abc\n", .escape_codes, "x", .{});
    defer none.deinit();
    try std.testing.expectEqual(@as(usize, 0), none.count);
}

test "grep stops reading after max_count lines" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .no_color };
    var r: std.Io.Reader = .fixed("a1\nb\na2\na3\nb\n");
    try std.testing.expectEqual(@as(usize, 2), try solution.grep(&r, t, "a", .{ .max_count = 2 }));
    try std.testing.expectEqualStrings("a1\na2\n", aw.written());
    try std.testing.expectEqualStrings("a3\nb\n", r.buffered());
    var zero: std.Io.Reader = .fixed("a\n");
    try std.testing.expectEqual(@as(usize, 0), try solution.grep(&zero, t, "a", .{ .max_count = 0 }));
    try std.testing.expectEqualStrings("a\n", zero.buffered());
}

test "grep streams through a small buffer" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .no_color };
    var buffer: [8]u8 = undefined;
    var r: std.testing.Reader = .init(&buffer, &.{
        .{ .buffer = "x one\nno" },
        .{ .buffer = "\nx two\n" },
        .{ .buffer = "y\nx three" },
    });
    try std.testing.expectEqual(@as(usize, 3), try solution.grep(&r.interface, t, "x", .{}));
    try std.testing.expectEqualStrings("x one\nx two\nx three\n", aw.written());
}

test "grep reports errors" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .no_color };
    var failing: std.Io.Reader = .failing;
    try std.testing.expectError(error.EmptyPattern, solution.grep(&failing, t, "", .{}));
    try std.testing.expectError(error.ReadFailed, solution.grep(&failing, t, "a", .{}));
    var buffer: [4]u8 = undefined;
    var long: std.testing.Reader = .init(&buffer, &.{.{ .buffer = "abcdefgh\n" }});
    try std.testing.expectError(error.StreamTooLong, solution.grep(&long.interface, t, "a", .{}));
}

test "grep fails when the writer is full" {
    var out: [6]u8 = undefined;
    var w: std.Io.Writer = .fixed(&out);
    const t: std.Io.Terminal = .{ .writer = &w, .mode = .escape_codes };
    var r: std.Io.Reader = .fixed("match\n");
    try std.testing.expectError(error.WriteFailed, solution.grep(&r, t, "match", .{}));
}
