const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;

const project_dir = task_env.task_dir ++ "/project";

const mutants = [_][]const u8{
    "m01_every_fourth_year",
    "m02_no_400_rule",
    "m03_april_31",
    "m04_any_day_up_to_31",
    "m05_unpadded_year",
    "m06_day_of_year_no_leap_day",
    "m07_weekday_before_1970",
    "m08_days_until_never_negative",
    "m09_order_day_before_month",
    "m10_february_in_previous_year",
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

/// Runs `tests.zig` with `@import("date")` resolved to `date_path`, relative to `project/`.
fn runTests(date_path: []const u8) !Output {
    const date_arg = try std.mem.concat(gpa, u8, &.{ "-Mdate=", date_path });
    defer gpa.free(date_arg);
    const result = try std.process.run(gpa, io, .{
        .argv = &.{ task_env.zig_exe, "test", "--dep", "date", "-Mroot=tests.zig", date_arg },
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
        const path = std.mem.concat(gpa, u8, &.{ "mutants/", job.name, ".zig" }) catch |err| {
            job.result = err;
            return;
        };
        defer gpa.free(path);
        job.result = runTests(path);
    }
};

/// Returns the description in the first line of a mutant, after `//! Mutant: `, or an empty string.
fn describe(buffer: []u8, name: []const u8) []const u8 {
    var path_buffer: [256]u8 = undefined;
    const path = std.fmt.bufPrint(&path_buffer, "{s}/mutants/{s}.zig", .{ project_dir, name }) catch return "";
    const file = std.Io.Dir.cwd().openFile(io, path, .{}) catch return "";
    defer file.close(io);
    var reader = file.reader(io, buffer);
    const line = reader.interface.takeDelimiterExclusive('\n') catch return "";
    const prefix = "//! Mutant: ";
    return if (std.mem.startsWith(u8, line, prefix)) line[prefix.len..] else line;
}

test "the tests pass on the correct implementation" {
    const output = try runTests("src/date.zig");
    defer output.deinit();
    if (!output.term.success()) {
        output.show();
        return error.TestFailedOnCorrectImplementation;
    }
    if (std.mem.find(u8, output.stderr, "\nAll ") == null) {
        output.show();
        std.debug.print("every test must pass, none may be skipped\n", .{});
        return error.TestFailedOnCorrectImplementation;
    }
}

test "the tests kill every mutant" {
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
            var buffer: [256]u8 = undefined;
            std.debug.print("mutant {s} survived: {s}\n", .{ job.name, describe(&buffer, job.name) });
        }
    }
    if (failure) |err| return err;
    try std.testing.expectEqual(@as(usize, 0), survivors);
}
