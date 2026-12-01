const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

const app_options: std.Options = .{
    .log_level = .warn,
    .log_scope_levels = &.{
        .{ .scope = .net, .level = .err },
        .{ .scope = .parser, .level = .debug },
        .{ .scope = .net, .level = .debug },
    },
};

test "enabled uses the global level for other scopes" {
    try std.testing.expect(solution.enabled(app_options, .err, .default));
    try std.testing.expect(solution.enabled(app_options, .warn, .default));
    try std.testing.expect(!solution.enabled(app_options, .info, .default));
    try std.testing.expect(!solution.enabled(app_options, .debug, .storage));
    try std.testing.expect(solution.enabled(app_options, .warn, .storage));
}

test "enabled uses the first matching scope level" {
    try std.testing.expect(solution.enabled(app_options, .debug, .parser));
    try std.testing.expect(solution.enabled(app_options, .info, .parser));
    try std.testing.expect(solution.enabled(app_options, .err, .net));
    try std.testing.expect(!solution.enabled(app_options, .warn, .net));
    try std.testing.expect(!solution.enabled(app_options, .debug, .net));
}

test "enabled follows the default options" {
    const defaults: std.Options = .{};
    try std.testing.expectEqual(std.log.default_level == .debug, solution.enabled(defaults, .debug, .default));
    try std.testing.expect(solution.enabled(defaults, .info, .anything));
    const quiet: std.Options = .{ .log_level = .err };
    try std.testing.expect(!solution.enabled(quiet, .warn, .default));
}

test "writeMessage formats every level" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writeMessage(&aw.writer, .err, .default, "disk {s} is full", .{"/dev/sda"});
    try solution.writeMessage(&aw.writer, .warn, .default, "retrying", .{});
    try solution.writeMessage(&aw.writer, .info, .default, "started {d} jobs", .{3});
    try solution.writeMessage(&aw.writer, .debug, .default, "", .{});
    try std.testing.expectEqualStrings(
        "error: disk /dev/sda is full\nwarning: retrying\ninfo: started 3 jobs\ndebug: \n",
        aw.written(),
    );
}

test "writeMessage names non-default scopes" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writeMessage(&aw.writer, .err, .net, "timeout after {d}s", .{5});
    try solution.writeMessage(&aw.writer, .debug, .json_parser, "token {c}", .{'{'});
    try std.testing.expectEqualStrings("error(net): timeout after 5s\ndebug(json_parser): token {\n", aw.written());
}

test "writeMessage fails when the writer is full" {
    var buffer: [8]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeMessage(&w, .info, .net, "connected", .{}));
}

test "Recorder writes enabled messages and counts dropped ones" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    var recorder: solution.Recorder(app_options) = .{ .out = &aw.writer };
    try recorder.log(.info, .default, "hidden", .{});
    try recorder.log(.warn, .default, "low disk", .{});
    try recorder.log(.debug, .parser, "token {d}", .{7});
    try recorder.log(.warn, .net, "slow", .{});
    try recorder.log(.err, .net, "down", .{});
    try std.testing.expectEqualStrings("warning: low disk\ndebug(parser): token 7\nerror(net): down\n", aw.written());
    try std.testing.expectEqual(@as(usize, 2), recorder.dropped);
}

test "Recorder scoped loggers use their scope" {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    var recorder: solution.Recorder(app_options) = .{ .out = &aw.writer };
    const parser = recorder.scoped(.parser);
    const net = recorder.scoped(.net);
    const main_log = recorder.scoped(.default);
    try parser.debug("line {d}", .{1});
    try parser.info("done", .{});
    try net.warn("ignored", .{});
    try net.err("refused", .{});
    try main_log.warn("careful", .{});
    try main_log.info("ignored", .{});
    try std.testing.expectEqualStrings(
        "debug(parser): line 1\ninfo(parser): done\nerror(net): refused\nwarning: careful\n",
        aw.written(),
    );
    try std.testing.expectEqual(@as(usize, 2), recorder.dropped);
}

test "Recorder fails when the writer is full" {
    var buffer: [4]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    var recorder: solution.Recorder(.{}) = .{ .out = &w };
    try std.testing.expectError(error.WriteFailed, recorder.log(.err, .default, "boom", .{}));
    try std.testing.expectError(error.WriteFailed, recorder.scoped(.db).err("boom", .{}));
    try std.testing.expectEqual(@as(usize, 0), recorder.dropped);
}
