const std = @import("std");
const solution = @import("solution.zig");

const Mode = enum { fast, safe, small };

const Options = struct {
    verbose: bool = false,
    dry_run: bool = true,
    jobs: u8 = 4,
    offset: i32 = 0,
    name: []const u8 = "out",
    mode: Mode = .safe,
};

const Required = struct {
    input: []const u8,
    count: u16,
    force: bool = false,
};

test "parse without arguments returns the defaults" {
    const options = try solution.parse(Options, &.{});
    try std.testing.expectEqual(false, options.verbose);
    try std.testing.expectEqual(true, options.dry_run);
    try std.testing.expectEqual(@as(u8, 4), options.jobs);
    try std.testing.expectEqual(@as(i32, 0), options.offset);
    try std.testing.expectEqualStrings("out", options.name);
    try std.testing.expectEqual(Mode.safe, options.mode);
}

test "parse sets and clears bool flags" {
    const options = try solution.parse(Options, &.{ "--verbose", "--no-dry-run" });
    try std.testing.expectEqual(true, options.verbose);
    try std.testing.expectEqual(false, options.dry_run);
    const again = try solution.parse(Options, &.{ "--no-verbose", "--dry-run" });
    try std.testing.expectEqual(false, again.verbose);
    try std.testing.expectEqual(true, again.dry_run);
}

test "parse reads values after equals signs" {
    const options = try solution.parse(Options, &.{ "--jobs=16", "--offset=-25", "--name=release", "--mode=fast" });
    try std.testing.expectEqual(@as(u8, 16), options.jobs);
    try std.testing.expectEqual(@as(i32, -25), options.offset);
    try std.testing.expectEqualStrings("release", options.name);
    try std.testing.expectEqual(Mode.fast, options.mode);
}

test "parse reads values from the next argument" {
    const options = try solution.parse(Options, &.{ "--jobs", "1", "--name", "--verbose", "--mode", "small" });
    try std.testing.expectEqual(@as(u8, 1), options.jobs);
    try std.testing.expectEqualStrings("--verbose", options.name);
    try std.testing.expectEqual(false, options.verbose);
    try std.testing.expectEqual(Mode.small, options.mode);
}

test "parse accepts empty strings and lets later flags win" {
    const options = try solution.parse(Options, &.{ "--name=a", "--jobs=2", "--name=", "--jobs", "3", "--verbose", "--no-verbose" });
    try std.testing.expectEqualStrings("", options.name);
    try std.testing.expectEqual(@as(u8, 3), options.jobs);
    try std.testing.expectEqual(false, options.verbose);
}

test "parse requires fields without defaults" {
    const required = try solution.parse(Required, &.{ "--count=3", "--input", "data.txt" });
    try std.testing.expectEqualStrings("data.txt", required.input);
    try std.testing.expectEqual(@as(u16, 3), required.count);
    try std.testing.expectEqual(false, required.force);
    try std.testing.expectError(error.MissingFlag, solution.parse(Required, &.{"--input=data.txt"}));
    try std.testing.expectError(error.MissingFlag, solution.parse(Required, &.{ "--count=1", "--force" }));
    try std.testing.expectError(error.MissingFlag, solution.parse(Required, &.{}));
}

test "parse accepts a struct without fields" {
    _ = try solution.parse(struct {}, &.{});
    try std.testing.expectError(error.UnknownFlag, solution.parse(struct {}, &.{"--verbose"}));
}

test "parse rejects unknown flags" {
    try std.testing.expectError(error.UnknownFlag, solution.parse(Options, &.{"--help"}));
    try std.testing.expectError(error.UnknownFlag, solution.parse(Options, &.{"--dry_run"}));
    try std.testing.expectError(error.UnknownFlag, solution.parse(Options, &.{"--no-jobs"}));
    try std.testing.expectError(error.UnknownFlag, solution.parse(Options, &.{"--"}));
    try std.testing.expectError(error.UnknownFlag, solution.parse(Options, &.{"--verbos"}));
}

test "parse rejects positional arguments" {
    try std.testing.expectError(error.UnexpectedArgument, solution.parse(Options, &.{"file.txt"}));
    try std.testing.expectError(error.UnexpectedArgument, solution.parse(Options, &.{ "--verbose", "-v" }));
    try std.testing.expectError(error.UnexpectedArgument, solution.parse(Options, &.{""}));
}

test "parse rejects missing values" {
    try std.testing.expectError(error.MissingValue, solution.parse(Options, &.{"--jobs"}));
    try std.testing.expectError(error.MissingValue, solution.parse(Options, &.{ "--verbose", "--name" }));
}

test "parse rejects invalid values" {
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--jobs=256"}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--jobs=-1"}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--jobs=four"}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--jobs="}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--offset=1.5"}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--mode=Fast"}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--verbose=true"}));
    try std.testing.expectError(error.InvalidValue, solution.parse(Options, &.{"--no-verbose="}));
}

test "parse reports the first invalid argument" {
    try std.testing.expectError(error.InvalidValue, solution.parse(Required, &.{ "--count=x", "extra" }));
    try std.testing.expectError(error.UnexpectedArgument, solution.parse(Required, &.{ "extra", "--count=x" }));
    try std.testing.expectError(error.UnknownFlag, solution.parse(Required, &.{"--other"}));
}
