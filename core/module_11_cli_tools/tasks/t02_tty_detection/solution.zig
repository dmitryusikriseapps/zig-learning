const std = @import("std");

/// The value of a `--color` option.
pub const ColorChoice = enum { auto, always, never };

/// Returns the choice whose tag name equals `value`, or `null`.
pub fn parseColorChoice(value: []const u8) ?ColorChoice {
    _ = value;
    @panic("TODO");
}

/// Returns the terminal mode for writing to `file` under `choice` and the environment `env`.
pub fn resolveMode(
    io: std.Io,
    file: std.Io.File,
    choice: ColorChoice,
    env: *const std.process.Environ.Map,
) std.Io.Cancelable!std.Io.Terminal.Mode {
    _ = io;
    _ = file;
    _ = choice;
    _ = env;
    @panic("TODO");
}

/// Writes `<done>/<total> (<percent>%)`, redrawing the current line in `escape_codes` mode.
pub fn writeProgress(t: std.Io.Terminal, done: u64, total: u64) std.Io.Writer.Error!void {
    _ = t;
    _ = done;
    _ = total;
    @panic("TODO");
}
