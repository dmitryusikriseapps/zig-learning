const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

test "parseColorChoice accepts tag names only" {
    try std.testing.expectEqual(solution.ColorChoice.auto, solution.parseColorChoice("auto").?);
    try std.testing.expectEqual(solution.ColorChoice.always, solution.parseColorChoice("always").?);
    try std.testing.expectEqual(solution.ColorChoice.never, solution.parseColorChoice("never").?);
    try std.testing.expectEqual(@as(?solution.ColorChoice, null), solution.parseColorChoice("Always"));
    try std.testing.expectEqual(@as(?solution.ColorChoice, null), solution.parseColorChoice(""));
    try std.testing.expectEqual(@as(?solution.ColorChoice, null), solution.parseColorChoice("yes"));
}

test "resolveMode follows always and never" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const file = try tmp.dir.createFile(io, "out.txt", .{});
    defer file.close(io);
    var env: std.process.Environ.Map = .init(gpa);
    defer env.deinit();
    try env.put("NO_COLOR", "1");
    try std.testing.expect((try solution.resolveMode(io, file, .always, &env)) == .escape_codes);
    env.clearRetainingCapacity();
    try env.put("CLICOLOR_FORCE", "1");
    try std.testing.expect((try solution.resolveMode(io, file, .never, &env)) == .no_color);
}

test "resolveMode auto disables colors for regular files" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const file = try tmp.dir.createFile(io, "out.txt", .{});
    defer file.close(io);
    var env: std.process.Environ.Map = .init(gpa);
    defer env.deinit();
    try std.testing.expect((try solution.resolveMode(io, file, .auto, &env)) == .no_color);
    try env.put("CLICOLOR_FORCE", "");
    try std.testing.expect((try solution.resolveMode(io, file, .auto, &env)) == .no_color);
}

test "resolveMode auto honors CLICOLOR_FORCE and NO_COLOR" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const file = try tmp.dir.createFile(io, "out.txt", .{});
    defer file.close(io);
    var env: std.process.Environ.Map = .init(gpa);
    defer env.deinit();
    try env.put("CLICOLOR_FORCE", "1");
    try std.testing.expect((try solution.resolveMode(io, file, .auto, &env)) == .escape_codes);
    try env.put("NO_COLOR", "");
    try std.testing.expect((try solution.resolveMode(io, file, .auto, &env)) == .escape_codes);
    try env.put("NO_COLOR", "1");
    try std.testing.expect((try solution.resolveMode(io, file, .auto, &env)) == .no_color);
}

test "writeProgress redraws the line on a terminal" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .escape_codes };
    try solution.writeProgress(t, 0, 3);
    try solution.writeProgress(t, 1, 3);
    try solution.writeProgress(t, 3, 3);
    try std.testing.expectEqualStrings(
        "\r\x1b[2K0/3 (0%)\r\x1b[2K1/3 (33%)\r\x1b[2K3/3 (100%)\n",
        aw.written(),
    );
}

test "writeProgress writes one line per call without a terminal" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .no_color };
    try solution.writeProgress(t, 2, 8);
    try solution.writeProgress(t, 8, 8);
    try std.testing.expectEqualStrings("2/8 (25%)\n8/8 (100%)\n", aw.written());
}

test "writeProgress handles an empty total and overshooting" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .escape_codes };
    try solution.writeProgress(t, 0, 0);
    try solution.writeProgress(t, 12, 10);
    try std.testing.expectEqualStrings("\r\x1b[2K0/0 (100%)\n\r\x1b[2K10/10 (100%)\n", aw.written());
}

test "writeProgress handles large counts" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    const t: std.Io.Terminal = .{ .writer = &aw.writer, .mode = .no_color };
    const total: u64 = std.math.maxInt(u64);
    try solution.writeProgress(t, total / 2, total);
    try std.testing.expectEqualStrings("9223372036854775807/18446744073709551615 (49%)\n", aw.written());
}

test "writeProgress fails when the writer is full" {
    var buffer: [6]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    const t: std.Io.Terminal = .{ .writer = &w, .mode = .escape_codes };
    try std.testing.expectError(error.WriteFailed, solution.writeProgress(t, 1, 2));
}
