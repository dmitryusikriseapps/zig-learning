const std = @import("std");

/// Discovers every `core/module_*/tasks/t*/solution_test.zig` and exposes:
///   zig build test                         run all task tests
///   zig build test -Dmodule=01             run the tests of one module
///   zig build test -Dmodule=01 -Dtask=03   run the tests of one task
///   zig build check                        compile all task tests without running them
pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const module_opt = b.option([]const u8, "module", "Only include module_<NN>_* (e.g. 01)");
    const task_opt = b.option([]const u8, "task", "Only include tasks/t<NN>_* (e.g. 03)");

    const test_step = b.step("test", "Run task tests");
    const check_step = b.step("check", "Compile task tests without running them");

    const module_prefix = if (module_opt) |m| b.fmt("module_{s}_", .{m}) else "module_";
    const task_prefix = if (task_opt) |t| b.fmt("t{s}_", .{t}) else "t";

    const io = b.graph.io;

    // The result of this function is cached. Every directory scanned below is
    // registered with dependOnDirectoryContents so that adding or removing a
    // module or task folder re-runs the scan (it is not recursive).
    b.dependOnDirectoryContents(b.path("."));
    var core_dir = b.root.openDir(io, "core", .{ .iterate = true }) catch return;
    defer core_dir.close(io);
    b.dependOnDirectoryContents(b.path("core"));

    var modules = core_dir.iterate();
    while (modules.next(io) catch |err| std.debug.panic("failed to read core/: {t}", .{err})) |module| {
        if (module.kind != .directory or !std.mem.startsWith(u8, module.name, module_prefix)) continue;

        const module_path = b.fmt("core/{s}", .{module.name});
        const tasks_path = b.fmt("{s}/tasks", .{module_path});
        b.dependOnDirectoryContents(b.path(module_path));

        var tasks_dir = b.root.openDir(io, tasks_path, .{ .iterate = true }) catch continue;
        defer tasks_dir.close(io);
        b.dependOnDirectoryContents(b.path(tasks_path));

        var tasks = tasks_dir.iterate();
        while (tasks.next(io) catch |err| std.debug.panic("failed to read {s}: {t}", .{ tasks_path, err })) |task| {
            if (task.kind != .directory or !std.mem.startsWith(u8, task.name, task_prefix)) continue;

            const task_test = b.addTest(.{
                .name = b.fmt("{s}-{s}", .{ module.name, task.name }),
                .root_module = b.createModule(.{
                    .root_source_file = b.path(b.fmt("{s}/{s}/solution_test.zig", .{ tasks_path, task.name })),
                    .target = target,
                    .optimize = optimize,
                }),
            });
            check_step.dependOn(&task_test.step);
            test_step.dependOn(&b.addRunArtifact(task_test).step);
        }
    }
}
