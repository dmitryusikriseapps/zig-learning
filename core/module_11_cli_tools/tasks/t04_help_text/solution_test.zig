const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn expectHelp(comptime Flags: type, program: []const u8, expected: []const u8) !void {
    var aw: std.Io.Writer.Allocating = .init(gpa);
    defer aw.deinit();
    try solution.writeHelp(Flags, &aw.writer, program);
    try std.testing.expectEqualStrings(expected, aw.written());
}

const Mode = enum { fast, safe, small };

const Build = struct {
    input: []const u8,
    verbose: bool = false,
    jobs: u8 = 4,
    offset: i32 = -1,
    name: []const u8 = "out",
    mode: Mode = .safe,
    very_long_flag_name: bool = true,

    pub const help = .{
        .input = "File to build",
        .jobs = "Parallel jobs",
        .mode = "Optimization mode",
        .very_long_flag_name = "Long",
    };
};

test "writeHelp describes every kind of field" {
    try expectHelp(Build, "zbuild",
        \\usage: zbuild --input <string> [options]
        \\
        \\options:
        \\  --input <string>     File to build (required)
        \\  --verbose            (default: false)
        \\  --jobs <int>         Parallel jobs (default: 4)
        \\  --offset <int>       (default: -1)
        \\  --name <string>      (default: "out")
        \\  --mode <fast|safe|small> Optimization mode (default: safe)
        \\  --very-long-flag-name Long (default: true)
        \\  --help               Show this help
        \\
    );
}

test "writeHelp works without a help declaration" {
    const Plain = struct {
        dry_run: bool = true,
        level: enum { low } = .low,
    };
    try expectHelp(Plain, "tool",
        \\usage: tool [options]
        \\
        \\options:
        \\  --dry-run            (default: true)
        \\  --level <low>        (default: low)
        \\  --help               Show this help
        \\
    );
}

test "writeHelp lists every required field in the usage line" {
    const Copy = struct {
        from: []const u8,
        force: bool,
        to: []const u8,
        retries: u3 = 0,
        label: []const u8 = "",

        pub const help = .{ .force = "Overwrite existing files", .unknown = "Ignored" };

        pub fn unused() void {}
    };
    try expectHelp(Copy, "copy",
        \\usage: copy --from <string> --force --to <string> [options]
        \\
        \\options:
        \\  --from <string>      (required)
        \\  --force              Overwrite existing files (required)
        \\  --to <string>        (required)
        \\  --retries <int>      (default: 0)
        \\  --label <string>     (default: "")
        \\  --help               Show this help
        \\
    );
}

test "writeHelp handles a struct without fields" {
    try expectHelp(struct {}, "empty",
        \\usage: empty [options]
        \\
        \\options:
        \\  --help               Show this help
        \\
    );
}

test "writeHelp fails when the writer is full" {
    var buffer: [32]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeHelp(Build, &w, "zbuild"));
}
