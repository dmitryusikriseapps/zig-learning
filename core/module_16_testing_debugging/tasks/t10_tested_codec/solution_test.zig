const std = @import("std");
const task_env = @import("task_env");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const io = std.testing.io;

test "isUnreserved accepts letters, digits and -._~" {
    for ("azAZ09-._~") |c| try std.testing.expect(solution.isUnreserved(c));
    for (" !\"#$%&'()*+,/:;<=>?@[\\]^`{|}\x00\x7f\x80\xff") |c| try std.testing.expect(!solution.isUnreserved(c));
}

test "encodedLen counts three bytes per escape" {
    try std.testing.expectEqual(@as(usize, 0), solution.encodedLen(""));
    try std.testing.expectEqual(@as(usize, 5), solution.encodedLen("ab-~."));
    try std.testing.expectEqual(@as(usize, 8), solution.encodedLen("a b\xff"));
}

test "encode escapes reserved bytes with uppercase hex" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("hello%20world", try solution.encode("hello world", &buffer));
    try std.testing.expectEqualStrings("a%2Bb%3Dc%26d", try solution.encode("a+b=c&d", &buffer));
    try std.testing.expectEqualStrings("%00%7F%80%FF", try solution.encode("\x00\x7f\x80\xff", &buffer));
    try std.testing.expectEqualStrings("%25-._~AZaz09", try solution.encode("%-._~AZaz09", &buffer));
    try std.testing.expectEqualStrings("", try solution.encode("", &buffer));
}

test "encode needs room for the whole encoding" {
    var buffer: [8]u8 = @splat('x');
    try std.testing.expectError(error.NoSpaceLeft, solution.encode("abc def", buffer[0..8]));
    try std.testing.expectEqualStrings("xxxxxxxx", &buffer);
    try std.testing.expectEqualStrings("abc%20de", try solution.encode("abc de", buffer[0..8]));
}

test "decode turns escapes into bytes" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("hello world", try solution.decode("hello%20world", &buffer));
    try std.testing.expectEqualStrings("\xff\xfe", try solution.decode("%ff%Fe", &buffer));
    try std.testing.expectEqualStrings("a+b c", try solution.decode("a+b%20c", &buffer));
    try std.testing.expectEqualStrings("100%", try solution.decode("100%25", &buffer));
    try std.testing.expectEqualStrings("é", try solution.decode("%C3%A9", &buffer));
    try std.testing.expectEqualStrings("", try solution.decode("", &buffer));
}

test "decode keeps bytes that need no escape" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("a b/c?d", try solution.decode("a b/c?d", &buffer));
}

test "decode rejects invalid escapes" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectError(error.InvalidEscape, solution.decode("%", &buffer));
    try std.testing.expectError(error.InvalidEscape, solution.decode("ab%4", &buffer));
    try std.testing.expectError(error.InvalidEscape, solution.decode("%G0", &buffer));
    try std.testing.expectError(error.InvalidEscape, solution.decode("%0g", &buffer));
    try std.testing.expectError(error.InvalidEscape, solution.decode("ok%%20", &buffer));
}

test "decode inverts encode" {
    var all: [256]u8 = undefined;
    for (&all, 0..) |*c, i| c.* = @intCast(i);
    var encoded: [3 * 256]u8 = undefined;
    var decoded: [3 * 256]u8 = undefined;
    const text = try solution.encode(&all, &encoded);
    try std.testing.expectEqual(solution.encodedLen(&all), text.len);
    try std.testing.expectEqualSlices(u8, &all, try solution.decode(text, &decoded));
}

const project_dir = task_env.task_dir ++ "/project";

const mutants = [_][]const u8{
    "m01_lowercase_hex",
    "m02_escapes_tilde",
    "m03_space_unescaped",
    "m04_plus_is_space",
    "m05_lenient_escapes",
    "m06_escape_counts_two",
    "m07_digits_reserved",
    "m08_stops_at_nul",
    "m09_truncates",
};

const Output = struct {
    term: std.process.Child.Term,
    stdout: []u8,
    stderr: []u8,

    fn deinit(output: Output) void {
        gpa.free(output.stdout);
        gpa.free(output.stderr);
    }

    /// Prints the output of the command, so that a failing check shows what `zig` reported.
    fn show(output: Output) void {
        std.debug.print("\n--- zig output ({f}) ---\n{s}{s}--- end of zig output ---\n", .{ output.term, output.stdout, output.stderr });
    }
};

/// Runs `project/tests.zig` with `@import("codec")` resolved to `../solution.zig`, or to a mutant that wraps it.
fn runProjectTests(mutant: ?[]const u8) !Output {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "test", "--dep", "codec", "-Mroot=tests.zig" });
    var codec_arg: ?[]u8 = null;
    defer if (codec_arg) |arg| gpa.free(arg);
    if (mutant) |name| {
        codec_arg = try std.mem.concat(gpa, u8, &.{ "-Mcodec=mutants/", name, ".zig" });
        try argv.appendSlice(gpa, &.{ "--dep", "real", codec_arg.?, "-Mreal=../solution.zig" });
    } else {
        try argv.append(gpa, "-Mcodec=../solution.zig");
    }
    const result = try std.process.run(gpa, io, .{
        .argv = argv.items,
        .cwd = .{ .path = project_dir },
        // A test that loops forever on a mutant produces no output.
        .timeout = .{ .duration = .{ .raw = .fromSeconds(120), .clock = .awake } },
    });
    return .{ .term = result.term, .stdout = result.stdout, .stderr = result.stderr };
}

const Job = struct {
    name: []const u8,
    result: anyerror!Output = error.NotRun,

    fn run(job: *Job) void {
        job.result = runProjectTests(job.name);
    }
};

test "the project tests pass on solution.zig and include a fuzz test" {
    const output = try runProjectTests(null);
    defer output.deinit();
    if (!output.term.success()) {
        output.show();
        return error.TestFailedOnSolution;
    }
    if (std.mem.find(u8, output.stderr, "\nAll ") == null or std.mem.find(u8, output.stderr, " fuzz tests found.\n") == null) {
        output.show();
        std.debug.print("every test must pass, none may be skipped, and one must call std.testing.fuzz\n", .{});
        return error.TestExpectedFuzzTest;
    }
}

test "the project tests kill every mutant" {
    var jobs: [mutants.len]Job = undefined;
    for (&jobs, mutants) |*job, name| job.* = .{ .name = name };
    var group: std.Io.Group = .init;
    for (&jobs) |*job| group.async(io, Job.run, .{job});
    try group.await(io);

    var survivors: usize = 0;
    var failure: ?anyerror = null;
    for (jobs) |job| {
        const output = job.result catch |err| switch (err) {
            // The tests hung on this mutant, which kills it too.
            error.Timeout => continue,
            else => {
                failure = err;
                continue;
            },
        };
        defer output.deinit();
        if (output.term.success()) {
            survivors += 1;
            std.debug.print("mutant {s} survived, see project/mutants/{s}.zig\n", .{ job.name, job.name });
        }
    }
    if (failure) |err| return err;
    try std.testing.expectEqual(@as(usize, 0), survivors);
}
