const std = @import("std");

const release_targets = [_][]const u8{
    "x86_64-linux-musl",
    "aarch64-linux-musl",
    "aarch64-macos",
    "x86_64-windows-gnu",
};

pub fn build(b: *std.Build) void {
    _ = b;
    @panic("TODO");
}
