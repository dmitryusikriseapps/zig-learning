const std = @import("std");
const Translator = @import("translate_c").Translator;

/// Discovers every `core/module_*/tasks/t*/solution_test.zig` and exposes:
///   zig build test                         run all task tests
///   zig build test -Dmodule=01             run the tests of one module
///   zig build test -Dmodule=01 -Dtask=03   run the tests of one task
///   zig build check                        compile all task tests without running them
///
/// A task folder may contain `c/`: its `*.c` files are compiled into the task
/// test, `c/` is an include path, libc is linked, and `c/api.h` is translated
/// with translate-c and importable as `@import("c")`.
///
/// Every task test can `@import("task_env")`, which provides `zig_exe`, the
/// absolute path of the running Zig compiler, and `task_dir`, the absolute path
/// of the task folder. Tests use them to run `zig build` or `zig test` on the
/// files of a task's `project/` folder. Zig cannot see those files as inputs of
/// the test, so the tests of a task with a `project/` folder are never cached.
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

            const task_path = b.fmt("{s}/{s}", .{ tasks_path, task.name });
            b.dependOnDirectoryContents(b.path(task_path));

            const root_module = b.createModule(.{
                .root_source_file = b.path(b.fmt("{s}/solution_test.zig", .{task_path})),
                .target = target,
                .optimize = optimize,
            });
            addCSources(b, root_module, task_path, target, optimize);

            const task_env = b.addOptions();
            task_env.addOption([]const u8, "zig_exe", b.graph.zig_exe);
            task_env.addOption([]const u8, "task_dir", absolutePath(b, task_path));
            root_module.addOptions("task_env", task_env);

            const task_test = b.addTest(.{
                .name = b.fmt("{s}-{s}", .{ module.name, task.name }),
                .root_module = root_module,
            });
            check_step.dependOn(&task_test.step);
            const run_test = b.addRunArtifact(task_test);
            run_test.has_side_effects = hasProject(b, task_path);
            test_step.dependOn(&run_test.step);
        }
    }
}

/// Returns the absolute path of `sub_path`, which is relative to the build root.
fn absolutePath(b: *std.Build, sub_path: []const u8) []const u8 {
    const io = b.graph.io;
    const root_relative = b.root.joinString(b.allocator, sub_path) catch @panic("OOM");
    return b.root.root_dir.handle.realPathFileAlloc(io, root_relative, b.allocator) catch |err|
        std.debug.panic("failed to resolve {s}: {t}", .{ sub_path, err });
}

/// Returns whether the task folder at `task_path` contains a `project/` folder.
fn hasProject(b: *std.Build, task_path: []const u8) bool {
    const io = b.graph.io;
    var project_dir = b.root.openDir(io, b.fmt("{s}/project", .{task_path}), .{}) catch return false;
    project_dir.close(io);
    return true;
}

/// Adds the C sources, include path, libc and translated `c/api.h` of a task's
/// `c/` folder to `root_module`. Does nothing when the folder does not exist.
fn addCSources(
    b: *std.Build,
    root_module: *std.Build.Module,
    task_path: []const u8,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) void {
    const io = b.graph.io;
    const c_path = b.fmt("{s}/c", .{task_path});
    var c_dir = b.root.openDir(io, c_path, .{ .iterate = true }) catch return;
    defer c_dir.close(io);
    b.dependOnDirectoryContents(b.path(c_path));

    root_module.link_libc = true;
    root_module.addIncludePath(b.path(c_path));

    var has_api_header = false;
    var entries = c_dir.iterate();
    while (entries.next(io) catch |err| std.debug.panic("failed to read {s}: {t}", .{ c_path, err })) |entry| {
        if (entry.kind != .file) continue;
        if (std.mem.endsWith(u8, entry.name, ".c")) {
            root_module.addCSourceFile(.{ .file = b.path(b.fmt("{s}/{s}", .{ c_path, entry.name })) });
        } else if (std.mem.eql(u8, entry.name, "api.h")) {
            has_api_header = true;
        }
    }

    if (has_api_header) {
        const translator: Translator = .init(b.dependency("translate_c", .{}), .{
            .c_source_file = b.path(b.fmt("{s}/api.h", .{c_path})),
            .target = target,
            .optimize = optimize,
        });
        translator.addIncludePath(b.path(c_path));
        root_module.addImport("c", translator.mod);
    }
}
