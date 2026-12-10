const std = @import("std");

/// Severity threshold of the log output.
pub const Level = enum { debug, info, warn, err };

/// Where log lines go.
pub const Output = union(enum) {
    stdout,
    file: []const u8,
    syslog: struct { facility: u8 = 1 },
};

/// Service configuration read from ZON.
pub const Config = struct {
    name: []const u8,
    port: u16 = 8080,
    level: Level = .info,
    tags: []const []const u8 = &.{},
    timeout_ms: ?u32 = null,
    output: Output = .stdout,
};

/// Errors of `parseConfig` and `applyOverrides`.
pub const ConfigError = error{ OutOfMemory, ParseZon, PrivilegedPort };

/// Returns the configuration in `defaults.zon`, imported at compile time.
pub fn defaults() Config {
    @panic("TODO");
}

/// Parses `source` into a `Config` allocated in `arena`, using `gpa` for scratch memory.
pub fn parseConfig(
    gpa: std.mem.Allocator,
    arena: std.mem.Allocator,
    source: [:0]const u8,
    diagnostics: *std.zon.parse.Diagnostics,
) ConfigError!Config {
    _ = gpa;
    _ = arena;
    _ = source;
    _ = diagnostics;
    @panic("TODO");
}

/// Updates the fields of `config` that `source` sets, allocating in `arena`.
pub fn applyOverrides(
    config: *Config,
    gpa: std.mem.Allocator,
    arena: std.mem.Allocator,
    source: [:0]const u8,
    diagnostics: *std.zon.parse.Diagnostics,
) ConfigError!void {
    _ = config;
    _ = gpa;
    _ = arena;
    _ = source;
    _ = diagnostics;
    @panic("TODO");
}

/// Returns `<path>:<line>:<column>: error: <message>` lines for the errors in `diagnostics`.
pub fn describeErrors(
    gpa: std.mem.Allocator,
    diagnostics: *const std.zon.parse.Diagnostics,
    path: []const u8,
) error{OutOfMemory}![]u8 {
    _ = gpa;
    _ = diagnostics;
    _ = path;
    @panic("TODO");
}

/// Writes `config` as ZON without the fields that have their default value.
pub fn serialize(config: Config, writer: *std.Io.Writer) std.Io.Writer.Error!void {
    _ = config;
    _ = writer;
    @panic("TODO");
}
