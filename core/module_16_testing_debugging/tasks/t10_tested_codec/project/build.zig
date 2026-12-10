const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const mutant = b.option([]const u8, "mutant", "Test mutants/<name>.zig instead of ../solution.zig, e.g. m01_lowercase_hex");

    const real = b.createModule(.{
        .root_source_file = b.path("../solution.zig"),
        .target = target,
        .optimize = optimize,
    });
    const codec = if (mutant) |name| b.createModule(.{
        .root_source_file = b.path(b.fmt("mutants/{s}.zig", .{name})),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "real", .module = real }},
    }) else real;

    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("tests.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "codec", .module = codec }},
        }),
    });

    const test_step = b.step("test", "Run tests.zig against ../solution.zig, or against a mutant with -Dmutant");
    test_step.dependOn(&b.addRunArtifact(tests).step);
}
