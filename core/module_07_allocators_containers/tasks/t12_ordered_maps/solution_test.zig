const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Settings = solution.Settings;
const Level = solution.Level;

fn expectKeys(expected: []const []const u8, settings: *const Settings) !void {
    try std.testing.expectEqual(expected.len, settings.count());
    for (expected, 0..) |key, i| {
        try std.testing.expectEqualStrings(key, settings.keyAt(i));
        try std.testing.expectEqual(@as(?usize, i), settings.indexOf(key));
    }
}

test "parse keeps the order of the lines" {
    var settings = try Settings.parse(gpa, "name=demo\nport=8080\nhost=localhost\n");
    defer settings.deinit(gpa);
    try expectKeys(&.{ "name", "port", "host" }, &settings);
    try std.testing.expectEqualStrings("demo", settings.valueAt(0));
    try std.testing.expectEqualStrings("8080", settings.valueAt(1));
    try std.testing.expectEqualStrings("localhost", settings.valueAt(2));
    try std.testing.expectEqualStrings("8080", settings.get("port").?);
    try std.testing.expectEqual(@as(?[]const u8, null), settings.get("missing"));
    try std.testing.expectEqual(@as(?usize, null), settings.indexOf("missing"));
}

test "parse borrows keys and values from the text" {
    const text = "key=value";
    var settings = try Settings.parse(gpa, text);
    defer settings.deinit(gpa);
    try std.testing.expectEqual(@as(*const u8, &text[0]), &settings.keyAt(0)[0]);
    try std.testing.expectEqual(@as(*const u8, &text[4]), &settings.valueAt(0)[0]);
}

test "parse skips empty lines and comments" {
    var settings = try Settings.parse(gpa, "\n# comment\na=1\n\n#b=2\nc=3");
    defer settings.deinit(gpa);
    try expectKeys(&.{ "a", "c" }, &settings);
}

test "parse splits on the first equals sign and allows empty values" {
    var settings = try Settings.parse(gpa, "url=a=b\nempty=\n");
    defer settings.deinit(gpa);
    try std.testing.expectEqualStrings("a=b", settings.get("url").?);
    try std.testing.expectEqualStrings("", settings.get("empty").?);
}

test "parse keeps the first position of a repeated key and its last value" {
    var settings = try Settings.parse(gpa, "a=1\nb=2\na=3\nc=4");
    defer settings.deinit(gpa);
    try expectKeys(&.{ "a", "b", "c" }, &settings);
    try std.testing.expectEqualStrings("3", settings.get("a").?);
}

test "parse of empty text has no settings" {
    var settings = try Settings.parse(gpa, "");
    defer settings.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), settings.count());
}

test "parse rejects invalid lines" {
    try std.testing.expectError(error.InvalidLine, Settings.parse(gpa, "a=1\nno equals sign\n"));
    try std.testing.expectError(error.InvalidLine, Settings.parse(gpa, "a=1\n=value\n"));
    try std.testing.expectError(error.InvalidLine, Settings.parse(gpa, " "));
}

fn parseScenario(allocator: std.mem.Allocator) !void {
    const text = "k0=0\nk1=1\nk2=2\nk3=3\nk4=4\nk5=5\nk6=6\nk7=7\nk8=8\nk9=9\nk10=10\nk11=11";
    var settings = try Settings.parse(allocator, text);
    defer settings.deinit(allocator);
    try std.testing.expectEqual(@as(usize, 12), settings.count());
}

test "parse leaks nothing under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, parseScenario, .{});
}

test "removeKeepOrder keeps the order of the other settings" {
    var settings = try Settings.parse(gpa, "a=1\nb=2\nc=3\nd=4");
    defer settings.deinit(gpa);
    try std.testing.expect(settings.removeKeepOrder("b"));
    try std.testing.expect(!settings.removeKeepOrder("b"));
    try expectKeys(&.{ "a", "c", "d" }, &settings);
    try std.testing.expectEqual(@as(?[]const u8, null), settings.get("b"));
}

test "removeFast moves the last setting into the gap" {
    var settings = try Settings.parse(gpa, "a=1\nb=2\nc=3\nd=4");
    defer settings.deinit(gpa);
    try std.testing.expect(settings.removeFast("b"));
    try std.testing.expect(!settings.removeFast("missing"));
    try expectKeys(&.{ "a", "d", "c" }, &settings);
    try std.testing.expectEqualStrings("4", settings.valueAt(1));
    try std.testing.expect(settings.removeFast("c"));
    try expectKeys(&.{ "a", "d" }, &settings);
}

test "sortByKey sorts by key and keeps lookups working" {
    const text = "zeta=26\nalpha=1\nmu=12\nbeta=2\nomega=24\ngamma=3\nkappa=10\ndelta=4\nepsilon=5\neta=7\ntheta=8\niota=9";
    var settings = try Settings.parse(gpa, text);
    defer settings.deinit(gpa);
    settings.sortByKey();
    const sorted = [_][]const u8{ "alpha", "beta", "delta", "epsilon", "eta", "gamma", "iota", "kappa", "mu", "omega", "theta", "zeta" };
    try expectKeys(&sorted, &settings);
    try std.testing.expectEqualStrings("12", settings.get("mu").?);
    try std.testing.expectEqualStrings("26", settings.valueAt(sorted.len - 1));
}

test "sortByKey compares bytewise" {
    var settings = try Settings.parse(gpa, "b=1\nB=2\nab=3\na=4");
    defer settings.deinit(gpa);
    settings.sortByKey();
    try expectKeys(&.{ "B", "a", "ab", "b" }, &settings);
}

test "render writes the settings in their current order" {
    var settings = try Settings.parse(gpa, "b=2\n# skipped\na=1\nc=\n");
    defer settings.deinit(gpa);
    const before = try settings.render(gpa);
    defer gpa.free(before);
    try std.testing.expectEqualStrings("b=2\na=1\nc=\n", before);
    _ = settings.removeFast("b");
    const after = try settings.render(gpa);
    defer gpa.free(after);
    try std.testing.expectEqualStrings("c=\na=1\n", after);
}

test "render of no settings is empty" {
    var settings = try Settings.parse(gpa, "");
    defer settings.deinit(gpa);
    const text = try settings.render(gpa);
    defer gpa.free(text);
    try std.testing.expectEqualStrings("", text);
}

test "render reports allocation failure" {
    var settings = try Settings.parse(gpa, "a=1");
    defer settings.deinit(gpa);
    try std.testing.expectError(error.OutOfMemory, settings.render(std.testing.failing_allocator));
}

test "uniqueInOrder keeps the first occurrence of every value" {
    const unique = try solution.uniqueInOrder(gpa, &.{ 5, 3, 5, 9, 3, 3, 1, 9 });
    defer gpa.free(unique);
    try std.testing.expectEqualSlices(u32, &.{ 5, 3, 9, 1 }, unique);
}

test "uniqueInOrder of many values" {
    var values: [200]u32 = undefined;
    for (&values, 0..) |*value, i| value.* = @intCast(50 - (i % 50));
    const unique = try solution.uniqueInOrder(gpa, &values);
    defer gpa.free(unique);
    try std.testing.expectEqual(@as(usize, 50), unique.len);
    for (unique, 0..) |value, i| try std.testing.expectEqual(@as(u32, @intCast(50 - i)), value);
}

test "uniqueInOrder of no values is empty" {
    const unique = try solution.uniqueInOrder(gpa, &.{});
    defer gpa.free(unique);
    try std.testing.expectEqual(@as(usize, 0), unique.len);
}

fn uniqueScenario(allocator: std.mem.Allocator) !void {
    var values: [40]u32 = undefined;
    for (&values, 0..) |*value, i| value.* = @intCast(i % 20);
    const unique = try solution.uniqueInOrder(allocator, &values);
    defer allocator.free(unique);
    try std.testing.expectEqual(@as(usize, 20), unique.len);
}

test "uniqueInOrder leaks nothing under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, uniqueScenario, .{});
}

test "histogram counts every level" {
    const counts = solution.histogram(&.{ .info, .err, .info, .debug, .info });
    try std.testing.expectEqual(@as(u32, 1), counts.get(.debug));
    try std.testing.expectEqual(@as(u32, 3), counts.get(.info));
    try std.testing.expectEqual(@as(u32, 0), counts.get(.warn));
    try std.testing.expectEqual(@as(u32, 1), counts.get(.err));
}

test "histogram of no levels is all zero" {
    const counts = solution.histogram(&.{});
    try std.testing.expectEqualSlices(u32, &.{ 0, 0, 0, 0 }, &counts.values);
}

test "mostCommon returns the level with the highest count" {
    const counts = solution.histogram(&.{ .warn, .err, .warn, .debug });
    try std.testing.expectEqual(@as(?Level, .warn), solution.mostCommon(&counts));
}

test "mostCommon prefers the earliest declared level on ties" {
    const tie = solution.histogram(&.{ .err, .info, .err, .info });
    try std.testing.expectEqual(@as(?Level, .info), solution.mostCommon(&tie));
    const single = solution.histogram(&.{.err});
    try std.testing.expectEqual(@as(?Level, .err), solution.mostCommon(&single));
}

test "mostCommon of all zero counts is null" {
    const counts = solution.histogram(&.{});
    try std.testing.expectEqual(@as(?Level, null), solution.mostCommon(&counts));
}

test "levelsPresent and levelsMissing" {
    const levels = [_]Level{ .err, .debug, .err };
    const present = solution.levelsPresent(&levels);
    try std.testing.expectEqual(@as(usize, 2), present.count());
    try std.testing.expect(present.contains(.debug));
    try std.testing.expect(present.contains(.err));
    try std.testing.expect(!present.contains(.info));

    const missing = solution.levelsMissing(&levels);
    try std.testing.expectEqual(@as(usize, 2), missing.count());
    try std.testing.expect(missing.contains(.info));
    try std.testing.expect(missing.contains(.warn));
    try std.testing.expect(!missing.contains(.err));
}

test "levelsPresent and levelsMissing of no levels" {
    try std.testing.expectEqual(@as(usize, 0), solution.levelsPresent(&.{}).count());
    try std.testing.expectEqual(@as(usize, 4), solution.levelsMissing(&.{}).count());
}
