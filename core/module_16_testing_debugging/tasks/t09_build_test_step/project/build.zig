const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const slug = b.addModule("slug", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    const exe = b.addExecutable(.{
        .name = "slugify",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "slug", .module = slug }},
        }),
    });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    run.addPassthruArgs();
    const run_step = b.step("run", "Print the slug of the arguments, e.g. zig build run -- Hello World");
    run_step.dependOn(&run.step);

    // TODO: add the options, the test-only modules, the `lib` and `exe` test artifacts and the
    // `test` step described in the README.
    @panic("TODO");
}
