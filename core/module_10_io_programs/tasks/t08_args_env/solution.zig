const std = @import("std");

/// Program configuration.
pub const Config = struct {
    verbose: bool = false,
    count: u32 = 1,
    name: []const u8 = "world",
    color: bool = true,
};

/// Errors returned by `parseArgs`.
pub const ArgsError = error{ UnknownFlag, MissingValue, InvalidCount };

/// Errors returned by `applyEnv`.
pub const EnvError = error{InvalidCount};

/// Errors returned by `resolve`.
pub const ResolveError = ArgsError || EnvError;

/// Returns `base` updated by the command-line arguments `args`.
pub fn parseArgs(base: Config, args: []const []const u8) ArgsError!Config {
    _ = base;
    _ = args;
    @panic("TODO");
}

/// Returns `base` updated by the environment variables in `env`.
pub fn applyEnv(base: Config, env: *const std.process.Environ.Map) EnvError!Config {
    _ = base;
    _ = env;
    @panic("TODO");
}

/// Applies `env` to the defaults, then `args`.
pub fn resolve(args: []const []const u8, env: *const std.process.Environ.Map) ResolveError!Config {
    _ = args;
    _ = env;
    @panic("TODO");
}
