const std = @import("std");
const solution = @import("solution.zig");

const Config = solution.Config;

fn expectConfig(expected: Config, actual: Config) !void {
    try std.testing.expectEqual(expected.verbose, actual.verbose);
    try std.testing.expectEqual(expected.count, actual.count);
    try std.testing.expectEqualStrings(expected.name, actual.name);
    try std.testing.expectEqual(expected.color, actual.color);
}

test "parseArgs without arguments returns the base" {
    try expectConfig(.{}, try solution.parseArgs(.{}, &.{}));
    try expectConfig(.{ .count = 7 }, try solution.parseArgs(.{ .count = 7 }, &.{}));
}

test "parseArgs reads every flag" {
    const config = try solution.parseArgs(.{}, &.{ "-v", "--count", "3", "--name", "Zig", "--no-color" });
    try expectConfig(.{ .verbose = true, .count = 3, .name = "Zig", .color = false }, config);
}

test "parseArgs reads inline values" {
    const config = try solution.parseArgs(.{}, &.{ "--verbose", "--count=12", "--name=Ziggy" });
    try expectConfig(.{ .verbose = true, .count = 12, .name = "Ziggy" }, config);
}

test "parseArgs lets later flags win" {
    const config = try solution.parseArgs(.{}, &.{ "--no-color", "--color", "--count=2", "--count", "5", "--name=a", "--name=" });
    try expectConfig(.{ .count = 5, .name = "" }, config);
}

test "parseArgs rejects unknown flags" {
    try std.testing.expectError(error.UnknownFlag, solution.parseArgs(.{}, &.{"--help"}));
    try std.testing.expectError(error.UnknownFlag, solution.parseArgs(.{}, &.{ "-v", "file.txt" }));
    try std.testing.expectError(error.UnknownFlag, solution.parseArgs(.{}, &.{"-V"}));
}

test "parseArgs rejects missing values" {
    try std.testing.expectError(error.MissingValue, solution.parseArgs(.{}, &.{"--count"}));
    try std.testing.expectError(error.MissingValue, solution.parseArgs(.{}, &.{ "-v", "--name" }));
}

test "parseArgs rejects invalid counts" {
    try std.testing.expectError(error.InvalidCount, solution.parseArgs(.{}, &.{ "--count", "0" }));
    try std.testing.expectError(error.InvalidCount, solution.parseArgs(.{}, &.{"--count=-1"}));
    try std.testing.expectError(error.InvalidCount, solution.parseArgs(.{}, &.{"--count=ten"}));
    try std.testing.expectError(error.InvalidCount, solution.parseArgs(.{}, &.{"--count=4294967296"}));
}

test "applyEnv without variables returns the base" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try expectConfig(.{}, try solution.applyEnv(.{}, &env));
}

test "applyEnv reads every variable" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try env.put("APP_VERBOSE", "1");
    try env.put("APP_COUNT", "9");
    try env.put("APP_NAME", "env");
    try env.put("NO_COLOR", "1");
    try expectConfig(.{ .verbose = true, .count = 9, .name = "env", .color = false }, try solution.applyEnv(.{}, &env));
}

test "applyEnv ignores empty and unrecognized values" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try env.put("APP_VERBOSE", "yes");
    try env.put("APP_NAME", "");
    try env.put("NO_COLOR", "");
    try env.put("OTHER", "x");
    const base: Config = .{ .verbose = true, .name = "base" };
    try expectConfig(base, try solution.applyEnv(base, &env));
}

test "applyEnv turns verbose off" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try env.put("APP_VERBOSE", "0");
    try expectConfig(.{}, try solution.applyEnv(.{ .verbose = true }, &env));
}

test "applyEnv rejects invalid counts" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try env.put("APP_COUNT", "0");
    try std.testing.expectError(error.InvalidCount, solution.applyEnv(.{}, &env));
    try env.put("APP_COUNT", "many");
    try std.testing.expectError(error.InvalidCount, solution.applyEnv(.{}, &env));
}

test "resolve uses defaults without args and env" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try expectConfig(.{}, try solution.resolve(&.{}, &env));
}

test "resolve lets args override env" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try env.put("APP_COUNT", "4");
    try env.put("APP_NAME", "env");
    try env.put("NO_COLOR", "1");
    const config = try solution.resolve(&.{ "--name", "arg", "--color" }, &env);
    try expectConfig(.{ .count = 4, .name = "arg" }, config);
}

test "resolve reports errors from env and args" {
    var env: std.process.Environ.Map = .init(std.testing.allocator);
    defer env.deinit();
    try std.testing.expectError(error.UnknownFlag, solution.resolve(&.{"-x"}, &env));
    try std.testing.expectError(error.MissingValue, solution.resolve(&.{"--name"}, &env));
    try env.put("APP_COUNT", "0");
    try std.testing.expectError(error.InvalidCount, solution.resolve(&.{}, &env));
}
