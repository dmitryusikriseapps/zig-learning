const std = @import("std");
const builtin = @import("builtin");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;
const project_dir = task_env.task_dir ++ "/project";

/// Runs `zig build <args>` in `project/` and returns its standard output, which the caller frees.
/// Fails, showing the standard error of the build, when it does not exit with code 0.
fn zigBuild(args: []const []const u8) ![]u8 {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build" });
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{ .argv = argv.items, .cwd = .{ .path = project_dir } });
    defer gpa.free(result.stderr);
    errdefer gpa.free(result.stdout);
    const ok = switch (result.term) {
        .exited => |code| code == 0,
        else => false,
    };
    if (!ok) {
        std.debug.print("zig build failed:\n{s}\n", .{result.stderr});
        return error.BuildFailed;
    }
    return result.stdout;
}

/// A temporary installation prefix.
const Prefix = struct {
    tmp: std.testing.TmpDir,
    path: [:0]u8,

    fn init() !Prefix {
        var tmp = std.testing.tmpDir(.{});
        errdefer tmp.cleanup();
        return .{ .tmp = tmp, .path = try tmp.dir.realPathFileAlloc(io, ".", gpa) };
    }

    fn deinit(self: *Prefix) void {
        gpa.free(self.path);
        self.tmp.cleanup();
    }

    fn exists(self: *const Prefix, sub_path: []const u8) bool {
        self.tmp.dir.access(io, sub_path, .{}) catch return false;
        return true;
    }

    fn read(self: *const Prefix, sub_path: []const u8) ![]u8 {
        return self.tmp.dir.readFileAlloc(io, sub_path, gpa, .limited(64 << 20));
    }
};

const elf_machine_x86_64 = 62;
const elf_machine_aarch64 = 183;
const macho_magic_64 = 0xfeedfacf;
const macho_cpu_arm64 = 0x0100000c;
const pe_machine_amd64 = 0x8664;

/// Expects a 64-bit little-endian ELF executable for `machine`.
fn expectElf(bytes: []const u8, machine: u16) !void {
    try std.testing.expect(bytes.len > 64);
    try std.testing.expectEqualStrings("\x7fELF", bytes[0..4]);
    try std.testing.expectEqual(@as(u8, 2), bytes[4]);
    try std.testing.expectEqual(@as(u8, 1), bytes[5]);
    try std.testing.expectEqual(machine, std.mem.readInt(u16, bytes[18..20], .little));
}

/// Expects a 64-bit Mach-O executable for arm64.
fn expectMachOArm64(bytes: []const u8) !void {
    try std.testing.expect(bytes.len > 32);
    try std.testing.expectEqual(@as(u32, macho_magic_64), std.mem.readInt(u32, bytes[0..4], .little));
    try std.testing.expectEqual(@as(u32, macho_cpu_arm64), std.mem.readInt(u32, bytes[4..8], .little));
}

/// Expects a PE executable for x86_64.
fn expectPeAmd64(bytes: []const u8) !void {
    try std.testing.expect(bytes.len > 0x40);
    try std.testing.expectEqualStrings("MZ", bytes[0..2]);
    const pe_offset = std.mem.readInt(u32, bytes[0x3c..0x40], .little);
    try std.testing.expect(bytes.len > pe_offset + 6);
    try std.testing.expectEqualStrings("PE\x00\x00", bytes[pe_offset..][0..4]);
    try std.testing.expectEqual(@as(u16, pe_machine_amd64), std.mem.readInt(u16, bytes[pe_offset + 4 ..][0..2], .little));
}

fn hasDebugInfo(bytes: []const u8) bool {
    return std.mem.find(u8, bytes, ".debug_info") != null;
}

test "-Dtarget cross-compiles the default install" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "--prefix", prefix.path, "-Dtarget=x86_64-linux-musl" });
    defer gpa.free(out);
    const bytes = try prefix.read("bin/hello");
    defer gpa.free(bytes);
    try expectElf(bytes, elf_machine_x86_64);
    try std.testing.expect(hasDebugInfo(bytes));
    try std.testing.expect(!prefix.exists("release"));
}

test "the native build runs" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "--prefix", prefix.path });
    defer gpa.free(out);
    const exe = try std.fs.path.join(gpa, &.{ prefix.path, "bin", "hello" });
    defer gpa.free(exe);
    const result = try std.process.run(gpa, io, .{ .argv = &.{exe} });
    defer gpa.free(result.stdout);
    defer gpa.free(result.stderr);
    const expected = std.fmt.comptimePrint("hello from {t}-{t}\n", .{ builtin.target.cpu.arch, builtin.target.os.tag });
    try std.testing.expectEqualStrings(expected, result.stdout);
}

test "release builds one small binary per target" {
    var prefix: Prefix = try .init();
    defer prefix.deinit();
    const out = try zigBuild(&.{ "release", "--prefix", prefix.path, "-Doptimize=Debug" });
    defer gpa.free(out);
    try std.testing.expectEqualStrings("", out);
    try std.testing.expect(!prefix.exists("bin"));

    const linux_x86_64 = try prefix.read("release/x86_64-linux-musl/hello");
    defer gpa.free(linux_x86_64);
    try expectElf(linux_x86_64, elf_machine_x86_64);
    try std.testing.expect(!hasDebugInfo(linux_x86_64));

    const linux_aarch64 = try prefix.read("release/aarch64-linux-musl/hello");
    defer gpa.free(linux_aarch64);
    try expectElf(linux_aarch64, elf_machine_aarch64);
    try std.testing.expect(!hasDebugInfo(linux_aarch64));

    const macos = try prefix.read("release/aarch64-macos/hello");
    defer gpa.free(macos);
    try expectMachOArm64(macos);

    const windows = try prefix.read("release/x86_64-windows-gnu/hello.exe");
    defer gpa.free(windows);
    try expectPeAmd64(windows);
    try std.testing.expect(!prefix.exists("release/x86_64-windows-gnu/hello"));
}
