const std = @import("std");

const dist_targets = [_][]const u8{
    "x86_64-linux-musl",
    "aarch64-macos",
};

pub fn build(b: *std.Build) void {
    _ = b;
    @panic("TODO");
}
