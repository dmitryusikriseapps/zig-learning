const std = @import("std");

const SourceLocation = std.lang.SourceLocation;

/// Writes `src` as `<file>:<line>:<column> in <fn_name>`.
pub fn formatLocation(src: SourceLocation, out: *std.Io.Writer) std.Io.Writer.Error!void {
    _ = src;
    _ = out;
    @panic("TODO");
}

/// Returns `<file>:<line>` of `src`, computed at compile time.
pub fn tag(comptime src: SourceLocation) []const u8 {
    _ = src;
    @panic("TODO");
}

/// Writes `check failed at <location>` and returns `error.CheckFailed` when `ok` is false.
pub fn check(ok: bool, src: SourceLocation, out: *std.Io.Writer) error{ CheckFailed, WriteFailed }!void {
    _ = ok;
    _ = src;
    _ = out;
    @panic("TODO");
}

/// Records where functions are entered and exited, with their nesting depth.
pub const Tracer = struct {
    events: [capacity]Event = undefined,
    len: usize = 0,
    depth: usize = 0,

    pub const capacity = 32;

    pub const Kind = enum { enter, exit };

    pub const Event = struct {
        kind: Kind,
        src: SourceLocation,
        depth: usize,
    };

    /// Records entering the function of `src` at the current depth, then increases the depth.
    pub fn enter(self: *Tracer, src: SourceLocation) error{TraceFull}!void {
        _ = self;
        _ = src;
        @panic("TODO");
    }

    /// Decreases the depth and records leaving the function of `src`, which must be the function of the open `enter`.
    pub fn exit(self: *Tracer, src: SourceLocation) error{ TraceFull, UnbalancedExit }!void {
        _ = self;
        _ = src;
        @panic("TODO");
    }

    /// Writes one line per event: two spaces per depth level, then `> ` or `< `, the function name and `(<file>:<line>)`.
    pub fn dump(self: *const Tracer, out: *std.Io.Writer) std.Io.Writer.Error!void {
        _ = self;
        _ = out;
        @panic("TODO");
    }
};
