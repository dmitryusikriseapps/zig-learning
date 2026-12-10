const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Config = solution.Config;

const Parsed = struct {
    arena: std.heap.ArenaAllocator,
    diagnostics: std.zon.parse.Diagnostics = .{ .errors = &.{} },

    fn init() Parsed {
        return .{ .arena = .init(gpa) };
    }

    fn deinit(self: *Parsed) void {
        self.arena.deinit();
    }

    fn parse(self: *Parsed, source: [:0]const u8) solution.ConfigError!Config {
        return solution.parseConfig(gpa, self.arena.allocator(), source, &self.diagnostics);
    }

    fn expectErrors(self: *Parsed, source: [:0]const u8, expected: []const u8) !void {
        try std.testing.expectError(error.ParseZon, self.parse(source));
        const text = try solution.describeErrors(gpa, &self.diagnostics, "app.zon");
        defer gpa.free(text);
        try std.testing.expectEqualStrings(expected, text);
    }
};

fn serialized(config: Config) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.serialize(config, &out.writer);
    return out.toOwnedSlice();
}

test "defaults comes from defaults.zon" {
    try std.testing.expectEqualDeep(Config{
        .name = "service",
        .port = 8080,
        .level = .info,
        .tags = &.{ "default", "local" },
        .timeout_ms = null,
        .output = .{ .file = "service.log" },
    }, solution.defaults());
}

test "parseConfig reads every field" {
    var p: Parsed = .init();
    defer p.deinit();
    const config = try p.parse(
        \\.{
        \\    .name = "api",
        \\    .port = 9000,
        \\    .level = .warn,
        \\    .tags = .{ "blue", "green", "eu" },
        \\    .timeout_ms = 250,
        \\    .output = .{ .syslog = .{ .facility = 4 } },
        \\}
    );
    try std.testing.expectEqualDeep(Config{
        .name = "api",
        .port = 9000,
        .level = .warn,
        .tags = &.{ "blue", "green", "eu" },
        .timeout_ms = 250,
        .output = .{ .syslog = .{ .facility = 4 } },
    }, config);
    try std.testing.expectEqual(@as(usize, 0), p.diagnostics.errors.len);
}

test "parseConfig fills in defaults" {
    var p: Parsed = .init();
    defer p.deinit();
    try std.testing.expectEqualDeep(Config{ .name = "min" }, try p.parse(".{ .name = \"min\" }"));
    const config = try p.parse(".{ .name = \"x\", .timeout_ms = null, .output = .{ .syslog = .{} } }");
    try std.testing.expectEqualDeep(Config{ .name = "x", .output = .{ .syslog = .{ .facility = 1 } } }, config);
    const file = try p.parse(".{ .output = .{ .file = \"a.log\" }, .name = \"y\", .tags = .{} }");
    try std.testing.expectEqualDeep(Config{ .name = "y", .output = .{ .file = "a.log" } }, file);
    const stdout = try p.parse(".{ .name = \"z\", .output = .stdout, .port = 1024 }");
    try std.testing.expectEqualDeep(Config{ .name = "z", .port = 1024 }, stdout);
}

test "parseConfig rejects privileged ports" {
    var p: Parsed = .init();
    defer p.deinit();
    try std.testing.expectError(error.PrivilegedPort, p.parse(".{ .name = \"x\", .port = 80 }"));
    try std.testing.expectError(error.PrivilegedPort, p.parse(".{ .name = \"x\", .port = 1023 }"));
}

test "parse errors are described with their location" {
    var p: Parsed = .init();
    defer p.deinit();
    try p.expectErrors(".{ .port = 9000 }", "app.zon:1:2: error: missing required field name");
    try p.expectErrors(".{ .name = \"x\", .port = \"high\" }", "app.zon:1:25: error: expected type 'u16'");
    try p.expectErrors(".{ .name = \"x\", .port = 70000 }", "app.zon:1:25: error: type 'u16' cannot represent value");
    try p.expectErrors(".{ .name = \"x\" .port = 1 }", "app.zon:1:22: error: expected ',' after initializer");
    try p.expectErrors(".{ .name = \"x\",\n  .output = .{ .pipe = 1 } }",
        \\app.zon:2:17: error: unexpected field 'pipe'
        \\app.zon:2:17: note: supported: 'stdout', 'file', 'syslog'
    );
    try p.expectErrors(".{ .name = \"x\", .level = .verbose }",
        \\app.zon:1:27: error: unexpected enum literal 'verbose'
        \\app.zon:1:27: note: supported: 'debug', 'info', 'warn', 'err'
    );
    try p.expectErrors(".{ .name = \"x\", .colour = .red }",
        \\app.zon:1:18: error: unexpected field 'colour'
        \\app.zon:1:18: note: supported: 'name', 'port', 'level', 'tags', 'timeout_ms', 'output'
    );
}

test "describeErrors is empty after a successful parse" {
    var p: Parsed = .init();
    defer p.deinit();
    _ = try p.parse(".{ .name = \"ok\" }");
    const text = try solution.describeErrors(gpa, &p.diagnostics, "app.zon");
    defer gpa.free(text);
    try std.testing.expectEqualStrings("", text);
}

test "applyOverrides changes only the given fields" {
    var p: Parsed = .init();
    defer p.deinit();
    var config = solution.defaults();
    try solution.applyOverrides(&config, gpa, p.arena.allocator(), ".{ .port = 9090, .level = .debug }", &p.diagnostics);
    try std.testing.expectEqualDeep(Config{
        .name = "service",
        .port = 9090,
        .level = .debug,
        .tags = &.{ "default", "local" },
        .output = .{ .file = "service.log" },
    }, config);
    try solution.applyOverrides(&config, gpa, p.arena.allocator(), ".{ .tags = .{\"prod\"}, .output = .stdout, .timeout_ms = 30 }", &p.diagnostics);
    try std.testing.expectEqualDeep(Config{
        .name = "service",
        .port = 9090,
        .level = .debug,
        .tags = &.{"prod"},
        .timeout_ms = 30,
    }, config);
}

test "applyOverrides leaves the config unchanged on errors" {
    var p: Parsed = .init();
    defer p.deinit();
    var config = solution.defaults();
    const arena = p.arena.allocator();
    try std.testing.expectError(error.PrivilegedPort, solution.applyOverrides(&config, gpa, arena, ".{ .level = .err, .port = 22 }", &p.diagnostics));
    try std.testing.expectError(error.ParseZon, solution.applyOverrides(&config, gpa, arena, ".{ .level = .err, .port = -1 }", &p.diagnostics));
    try std.testing.expectError(error.ParseZon, solution.applyOverrides(&config, gpa, arena, ".{ .name = \"new\", .level = 3 }", &p.diagnostics));
    try std.testing.expectEqualDeep(solution.defaults(), config);
}

test "serialize omits fields with default values" {
    const minimal = try serialized(.{ .name = "a" });
    defer gpa.free(minimal);
    try std.testing.expectEqualStrings(".{ .name = \"a\" }", minimal);

    const defaults = try serialized(solution.defaults());
    defer gpa.free(defaults);
    try std.testing.expectEqualStrings(
        \\.{
        \\    .name = "service",
        \\    .tags = .{ "default", "local" },
        \\    .output = .{ .file = "service.log" },
        \\}
    , defaults);

    const full = try serialized(.{
        .name = "a",
        .port = 1080,
        .level = .err,
        .tags = &.{"x"},
        .timeout_ms = 5,
        .output = .{ .syslog = .{ .facility = 3 } },
    });
    defer gpa.free(full);
    try std.testing.expectEqualStrings(
        \\.{
        \\    .name = "a",
        \\    .port = 1080,
        \\    .level = .err,
        \\    .tags = .{"x"},
        \\    .timeout_ms = 5,
        \\    .output = .{ .syslog = .{ .facility = 3 } },
        \\}
    , full);
}

test "serialize output parses back to the same config" {
    var p: Parsed = .init();
    defer p.deinit();
    const original: Config = .{
        .name = "round \"trip\"",
        .port = 65535,
        .level = .warn,
        .tags = &.{ "a b", "\n" },
        .timeout_ms = 0,
        .output = .{ .syslog = .{} },
    };
    const text = try serialized(original);
    defer gpa.free(text);
    const source = try gpa.dupeSentinel(u8, text, 0);
    defer gpa.free(source);
    try std.testing.expectEqualDeep(original, try p.parse(source));
}
