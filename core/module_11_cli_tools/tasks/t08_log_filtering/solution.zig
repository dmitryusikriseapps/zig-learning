const std = @import("std");

/// Returns whether a message of `level` in `scope` is logged under `options`.
pub fn enabled(comptime options: std.Options, comptime level: std.log.Level, comptime scope: @EnumLiteral()) bool {
    _ = options;
    _ = level;
    _ = scope;
    @panic("TODO");
}

/// Writes `<level>(<scope>): <message>\n`, leaving out `(<scope>)` for the default scope.
pub fn writeMessage(
    w: *std.Io.Writer,
    comptime level: std.log.Level,
    comptime scope: @EnumLiteral(),
    comptime format: []const u8,
    args: anytype,
) std.Io.Writer.Error!void {
    _ = w;
    _ = level;
    _ = scope;
    _ = format;
    _ = args;
    @panic("TODO");
}

/// Returns a logger that writes the messages enabled under `options` to `out` and counts the others.
pub fn Recorder(comptime options: std.Options) type {
    _ = options;
    return struct {
        const Self = @This();

        out: *std.Io.Writer,
        dropped: usize = 0,

        /// Writes the message when it is enabled, and otherwise adds `1` to `dropped`.
        pub fn log(
            self: *Self,
            comptime level: std.log.Level,
            comptime scope: @EnumLiteral(),
            comptime format: []const u8,
            args: anytype,
        ) std.Io.Writer.Error!void {
            _ = self;
            _ = level;
            _ = scope;
            _ = format;
            _ = args;
            @panic("TODO");
        }

        /// Returns a logger for messages in `scope`.
        pub fn scoped(self: *Self, comptime scope: @EnumLiteral()) Scoped(scope) {
            _ = self;
            @panic("TODO");
        }

        /// A logger for messages in `scope` with one method per level.
        pub fn Scoped(comptime scope: @EnumLiteral()) type {
            _ = scope;
            return struct {
                recorder: *Self,

                /// Logs an `err` message.
                pub fn err(self: @This(), comptime format: []const u8, args: anytype) std.Io.Writer.Error!void {
                    _ = self;
                    _ = format;
                    _ = args;
                    @panic("TODO");
                }

                /// Logs a `warn` message.
                pub fn warn(self: @This(), comptime format: []const u8, args: anytype) std.Io.Writer.Error!void {
                    _ = self;
                    _ = format;
                    _ = args;
                    @panic("TODO");
                }

                /// Logs an `info` message.
                pub fn info(self: @This(), comptime format: []const u8, args: anytype) std.Io.Writer.Error!void {
                    _ = self;
                    _ = format;
                    _ = args;
                    @panic("TODO");
                }

                /// Logs a `debug` message.
                pub fn debug(self: @This(), comptime format: []const u8, args: anytype) std.Io.Writer.Error!void {
                    _ = self;
                    _ = format;
                    _ = args;
                    @panic("TODO");
                }
            };
        }
    };
}
