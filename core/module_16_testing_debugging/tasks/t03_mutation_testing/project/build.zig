const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const mutant = b.option([]const u8, "mutant", "Test mutants/<name>.zig instead of src/date.zig, e.g. m03_april_31");

    const date_path = if (mutant) |name| b.fmt("mutants/{s}.zig", .{name}) else "src/date.zig";
    const date = b.createModule(.{
        .root_source_file = b.path(date_path),
        .target = target,
        .optimize = optimize,
    });
    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("tests.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "date", .module = date }},
        }),
    });

    const test_step = b.step("test", "Run tests.zig against src/date.zig, or against a mutant with -Dmutant");
    test_step.dependOn(&b.addRunArtifact(tests).step);
}
