const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const intmath = b.addModule("intmath", .{
        .root_source_file = b.path("src/intmath.zig"),
        .target = target,
        .optimize = optimize,
    });

    const tests = b.addTest(.{ .root_module = intmath });
    b.step("test", "Run intmath tests").dependOn(&b.addRunArtifact(tests).step);
}
