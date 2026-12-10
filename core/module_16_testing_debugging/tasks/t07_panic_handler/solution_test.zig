const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;

const project_dir = task_env.task_dir ++ "/project";

const Output = struct {
    term: std.process.Child.Term,
    stdout: []u8,
    stderr: []u8,

    fn deinit(output: Output) void {
        gpa.free(output.stdout);
        gpa.free(output.stderr);
    }

    /// Prints the output of the command, so that a failing check shows what it reported.
    fn show(output: Output, what: []const u8) void {
        std.debug.print("\n--- {s} ({f}) ---\nstdout:\n{s}\nstderr:\n{s}\n--- end ---\n", .{ what, output.term, output.stdout, output.stderr });
    }
};

fn run(argv: []const []const u8, environ_map: ?*const std.process.Environ.Map) !Output {
    const result = try std.process.run(gpa, io, .{
        .argv = argv,
        .cwd = .{ .path = project_dir },
        .environ_map = environ_map,
    });
    return .{ .term = result.term, .stdout = result.stdout, .stderr = result.stderr };
}

/// The program built into a temporary prefix with one optimize mode.
const Program = struct {
    tmp: std.testing.TmpDir,
    exe_path: []u8,

    fn build(optimize: []const u8) !Program {
        var tmp = std.testing.tmpDir(.{});
        errdefer tmp.cleanup();
        const prefix = try tmp.dir.realPathFileAlloc(io, ".", gpa);
        defer gpa.free(prefix);
        const optimize_arg = try std.mem.concat(gpa, u8, &.{ "-Doptimize=", optimize });
        defer gpa.free(optimize_arg);
        const output = try run(&.{ task_env.zig_exe, "build", optimize_arg, "--prefix", prefix }, null);
        defer output.deinit();
        if (!output.term.success()) {
            output.show("zig build");
            return error.BuildFailed;
        }
        return .{ .tmp = tmp, .exe_path = try std.fs.path.join(gpa, &.{ prefix, "bin", "crash" }) };
    }

    fn deinit(program: *Program) void {
        gpa.free(program.exe_path);
        program.tmp.cleanup();
    }

    fn start(program: Program, args: []const []const u8, trace: bool) !Output {
        var environ_map = try std.testing.environ.createMap(gpa);
        defer environ_map.deinit();
        if (trace) try environ_map.put("CRASH_TRACE", "1") else _ = environ_map.swapRemove("CRASH_TRACE");
        var argv: std.ArrayList([]const u8) = .empty;
        defer argv.deinit(gpa);
        try argv.append(gpa, program.exe_path);
        try argv.appendSlice(gpa, args);
        return run(argv.items, &environ_map);
    }

    /// Runs the program and expects it to exit with `code`, `stdout` and `stderr`.
    fn expect(program: Program, args: []const []const u8, code: u8, stdout: []const u8, stderr: []const u8) !void {
        const output = try program.start(args, false);
        defer output.deinit();
        errdefer output.show(args[0]);
        try std.testing.expect(output.term == .exited);
        try std.testing.expectEqual(code, output.term.exited);
        try std.testing.expectEqualStrings(stdout, output.stdout);
        try std.testing.expectEqualStrings(stderr, output.stderr);
    }
};

test "safety checks reach the panic handler in Debug builds" {
    var program: Program = try .build("Debug");
    defer program.deinit();
    try program.expect(&.{"ok"}, 0, "ok\n", "");
    try program.expect(&.{ "overflow", "3" }, 0, "4\n", "");
    try program.expect(&.{ "overflow", "255" }, 70, "", "crash: integer overflow\n");
    try program.expect(&.{ "index", "1" }, 0, "20\n", "");
    try program.expect(&.{ "index", "5" }, 70, "", "crash: index out of bounds: index 5, len 3\n");
    try program.expect(&.{ "null", "7" }, 0, "7\n", "");
    try program.expect(&.{ "null", "0" }, 70, "", "crash: attempt to use null value\n");
    try program.expect(&.{ "cast", "200" }, 0, "200\n", "");
    try program.expect(&.{ "cast", "300" }, 70, "", "crash: integer does not fit in destination type\n");
    try program.expect(&.{ "unreachable", "4" }, 0, "4\n", "");
    try program.expect(&.{ "unreachable", "3" }, 70, "", "crash: reached unreachable code\n");
    try program.expect(&.{ "unwrap", "5" }, 0, "5\n", "");
    try program.expect(&.{ "unwrap", "0" }, 70, "", "crash: attempt to unwrap error: NotFound\n");
    try program.expect(&.{ "panic", "3" }, 70, "", "crash: gave up after 3 attempts\n");
}

test "the handler prints a stack trace from the failing function" {
    var program: Program = try .build("Debug");
    defer program.deinit();
    const output = try program.start(&.{ "overflow", "255" }, true);
    defer output.deinit();
    errdefer output.show("overflow 255 with CRASH_TRACE=1");
    try std.testing.expect(output.term == .exited);
    try std.testing.expectEqual(@as(u8, 70), output.term.exited);
    try std.testing.expectStringStartsWith(output.stderr, "crash: integer overflow\n");
    const frame = std.mem.find(u8, output.stderr, " in ") orelse return error.TestExpectedStackTrace;
    try std.testing.expectStringStartsWith(output.stderr[frame..], " in overflow (");
    try std.testing.expect(std.mem.find(u8, output.stderr, " in main (") != null);
}

test "returning an error from main does not panic" {
    var program: Program = try .build("Debug");
    defer program.deinit();
    const output = try program.start(&.{"fail"}, false);
    defer output.deinit();
    errdefer output.show("fail");
    try std.testing.expect(output.term == .exited);
    try std.testing.expectEqual(@as(u8, 1), output.term.exited);
    try std.testing.expectStringStartsWith(output.stderr, "error: Failed\n");
}

test "@trap ends the process with a signal" {
    var program: Program = try .build("Debug");
    defer program.deinit();
    const output = try program.start(&.{"trap"}, false);
    defer output.deinit();
    errdefer output.show("trap");
    try std.testing.expect(output.term == .signal);
    try std.testing.expectEqualStrings("", output.stderr);
}

test "safety checks reach the panic handler in ReleaseSafe builds" {
    var program: Program = try .build("ReleaseSafe");
    defer program.deinit();
    try program.expect(&.{ "overflow", "3" }, 0, "4\n", "");
    try program.expect(&.{ "overflow", "255" }, 70, "", "crash: integer overflow\n");
    try program.expect(&.{ "index", "5" }, 70, "", "crash: index out of bounds: index 5, len 3\n");
    try program.expect(&.{ "null", "0" }, 70, "", "crash: attempt to use null value\n");
    try program.expect(&.{ "cast", "300" }, 70, "", "crash: integer does not fit in destination type\n");
    try program.expect(&.{ "unwrap", "0" }, 70, "", "crash: attempt to unwrap error: NotFound\n");
}
