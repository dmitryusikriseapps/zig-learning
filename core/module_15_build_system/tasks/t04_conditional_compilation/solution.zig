const std = @import("std");
const builtin = @import("builtin");

/// Platform families that `platformOf` distinguishes.
pub const Platform = enum { linux, darwin, windows, wasm, other };

/// Returns the platform family of `target`.
pub fn platformOf(target: *const std.Target) Platform {
    _ = target;
    @panic("TODO");
}

/// Returns the platform family of the compilation target, computed at compile time.
pub fn nativePlatform() Platform {
    @panic("TODO");
}

/// Writes the file name of an executable called `name` on `target` to `buffer` and returns it.
pub fn exeName(buffer: []u8, target: *const std.Target, name: []const u8) error{NoSpaceLeft}![]u8 {
    _ = buffer;
    _ = target;
    _ = name;
    @panic("TODO");
}

/// Writes the file name of a dynamic library called `name` on `target` to `buffer` and returns it.
pub fn dynamicLibName(buffer: []u8, target: *const std.Target, name: []const u8) error{NoSpaceLeft}![]u8 {
    _ = buffer;
    _ = target;
    _ = name;
    @panic("TODO");
}

/// Writes `<arch>-<os> <bits>-bit <endian>-endian` for `target` to `buffer` and returns it.
pub fn describe(buffer: []u8, target: *const std.Target) error{NoSpaceLeft}![]u8 {
    _ = buffer;
    _ = target;
    @panic("TODO");
}

/// Facts about the current compilation.
pub const BuildInfo = struct {
    optimize: std.lang.Optimize,
    safety_checks: bool,
    is_test: bool,
    single_threaded: bool,
    link_libc: bool,
};

/// Returns the facts about the current compilation.
pub fn buildInfo() BuildInfo {
    @panic("TODO");
}

/// Returns the default page size of the compilation target.
pub fn pageSize() usize {
    @panic("TODO");
}
