const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

const Output = struct {
    aw: std.Io.Writer.Allocating,

    fn init() Output {
        return .{ .aw = .init(gpa) };
    }

    fn deinit(self: *Output) void {
        self.aw.deinit();
    }

    fn terminal(self: *Output, mode: std.Io.Terminal.Mode) std.Io.Terminal {
        return .{ .writer = &self.aw.writer, .mode = mode };
    }
};

test "levelColor maps every level" {
    try std.testing.expectEqual(std.Io.Terminal.Color.red, solution.levelColor(.err));
    try std.testing.expectEqual(std.Io.Terminal.Color.yellow, solution.levelColor(.warn));
    try std.testing.expectEqual(std.Io.Terminal.Color.green, solution.levelColor(.info));
    try std.testing.expectEqual(std.Io.Terminal.Color.bright_black, solution.levelColor(.debug));
}

test "writeStatus colors the tag" {
    var out: Output = .init();
    defer out.deinit();
    const t = out.terminal(.escape_codes);
    try solution.writeStatus(t, true, "build");
    try solution.writeStatus(t, false, "tests");
    try std.testing.expectEqualStrings(
        "[\x1b[1m\x1b[32mPASS\x1b[0m] build\n[\x1b[1m\x1b[31mFAIL\x1b[0m] tests\n",
        out.aw.written(),
    );
}

test "writeStatus writes plain text without colors" {
    var out: Output = .init();
    defer out.deinit();
    const t = out.terminal(.no_color);
    try solution.writeStatus(t, true, "build");
    try solution.writeStatus(t, false, "");
    try std.testing.expectEqualStrings("[PASS] build\n[FAIL] \n", out.aw.written());
}

test "writeDiffLine colors added, removed and hunk lines" {
    var out: Output = .init();
    defer out.deinit();
    const t = out.terminal(.escape_codes);
    try solution.writeDiffLine(t, "+added");
    try solution.writeDiffLine(t, "-removed");
    try solution.writeDiffLine(t, "@@ -1,2 +1,3 @@");
    try std.testing.expectEqualStrings(
        "\x1b[32m+added\x1b[0m\n\x1b[31m-removed\x1b[0m\n\x1b[36m@@ -1,2 +1,3 @@\x1b[0m\n",
        out.aw.written(),
    );
}

test "writeDiffLine makes file headers bold" {
    var out: Output = .init();
    defer out.deinit();
    const t = out.terminal(.escape_codes);
    try solution.writeDiffLine(t, "--- a/main.zig");
    try solution.writeDiffLine(t, "+++ b/main.zig");
    try solution.writeDiffLine(t, "+++");
    try std.testing.expectEqualStrings(
        "\x1b[1m--- a/main.zig\x1b[0m\n\x1b[1m+++ b/main.zig\x1b[0m\n\x1b[32m+++\x1b[0m\n",
        out.aw.written(),
    );
}

test "writeDiffLine leaves context lines uncolored" {
    var out: Output = .init();
    defer out.deinit();
    const t = out.terminal(.escape_codes);
    try solution.writeDiffLine(t, " context");
    try solution.writeDiffLine(t, "");
    try solution.writeDiffLine(t, "@ single");
    try std.testing.expectEqualStrings(" context\n\n@ single\n", out.aw.written());
}

test "writeDiffLine writes plain text without colors" {
    var out: Output = .init();
    defer out.deinit();
    const t = out.terminal(.no_color);
    try solution.writeDiffLine(t, "+++ b/x");
    try solution.writeDiffLine(t, "-y");
    try std.testing.expectEqualStrings("+++ b/x\n-y\n", out.aw.written());
}

test "every function fails when the writer is full" {
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    const t: std.Io.Terminal = .{ .writer = &w, .mode = .escape_codes };
    try std.testing.expectError(error.WriteFailed, solution.writeStatus(t, true, "build"));
    w = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeDiffLine(t, "+added"));
    w = .fixed(&buffer);
    const plain: std.Io.Terminal = .{ .writer = &w, .mode = .no_color };
    try std.testing.expectError(error.WriteFailed, solution.writeDiffLine(plain, "context"));
}

test "stripEscapes removes color codes" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings(
        "[PASS] build",
        try solution.stripEscapes("[\x1b[1m\x1b[32mPASS\x1b[0m] build", &buffer),
    );
    try std.testing.expectEqualStrings("plain", try solution.stripEscapes("plain", &buffer));
    try std.testing.expectEqualStrings("", try solution.stripEscapes("", &buffer));
}

test "stripEscapes removes sequences with parameters" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("\r50%", try solution.stripEscapes("\r\x1b[2K50%", &buffer));
    try std.testing.expectEqualStrings("ab", try solution.stripEscapes("a\x1b[38;5;208mb", &buffer));
}

test "stripEscapes handles incomplete and lone escapes" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("text", try solution.stripEscapes("text\x1b[31", &buffer));
    try std.testing.expectEqualStrings("a\x1bb", try solution.stripEscapes("a\x1bb", &buffer));
    try std.testing.expectEqualStrings("end\x1b", try solution.stripEscapes("end\x1b", &buffer));
}

test "stripEscapes reports a full buffer" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.stripEscapes("\x1b[1mhello\x1b[0m", &buffer));
    try std.testing.expectEqualStrings("hell", try solution.stripEscapes("\x1b[1mhell\x1b[0m", &buffer));
}
