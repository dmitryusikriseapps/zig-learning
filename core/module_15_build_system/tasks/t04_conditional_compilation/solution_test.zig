const std = @import("std");
const builtin = @import("builtin");
const solution = @import("solution.zig");

fn resolve(triple: []const u8) !std.Target {
    const query = try std.Target.Query.parse(.{ .arch_os_abi = triple });
    return std.zig.system.resolveTargetQuery(std.testing.io, query);
}

test "platformOf classifies targets" {
    const cases = [_]struct { []const u8, solution.Platform }{
        .{ "x86_64-linux-musl", .linux },
        .{ "aarch64-linux-gnu", .linux },
        .{ "aarch64-macos", .darwin },
        .{ "aarch64-ios", .darwin },
        .{ "x86_64-windows-gnu", .windows },
        .{ "wasm32-wasi", .wasm },
        .{ "wasm32-freestanding", .wasm },
        .{ "x86_64-freebsd", .other },
        .{ "riscv64-freestanding", .other },
    };
    for (cases) |case| {
        const target = try resolve(case[0]);
        try std.testing.expectEqual(case[1], solution.platformOf(&target));
    }
}

test "nativePlatform matches the compilation target" {
    const expected: solution.Platform = switch (builtin.target.os.tag) {
        .linux => .linux,
        .windows => .windows,
        .macos, .ios, .tvos, .watchos, .visionos => .darwin,
        else => .other,
    };
    try std.testing.expectEqual(expected, solution.nativePlatform());
    try std.testing.expectEqual(solution.platformOf(&builtin.target), solution.nativePlatform());
}

test "exeName adds the target's executable extension" {
    var buffer: [32]u8 = undefined;
    const cases = [_][2][]const u8{
        .{ "x86_64-linux-musl", "tool" },
        .{ "aarch64-macos", "tool" },
        .{ "x86_64-windows-gnu", "tool.exe" },
        .{ "x86_64-windows-msvc", "tool.exe" },
        .{ "wasm32-wasi", "tool.wasm" },
        .{ "wasm32-freestanding", "tool.wasm" },
    };
    for (cases) |case| {
        const target = try resolve(case[0]);
        try std.testing.expectEqualStrings(case[1], try solution.exeName(&buffer, &target, "tool"));
    }
}

test "dynamicLibName adds the target's prefix and suffix" {
    var buffer: [32]u8 = undefined;
    const cases = [_][2][]const u8{
        .{ "x86_64-linux-gnu", "libzap.so" },
        .{ "aarch64-macos", "libzap.dylib" },
        .{ "x86_64-windows-msvc", "zap.dll" },
        .{ "x86_64-windows-gnu", "zap.dll" },
        .{ "x86_64-freebsd", "libzap.so" },
    };
    for (cases) |case| {
        const target = try resolve(case[0]);
        try std.testing.expectEqualStrings(case[1], try solution.dynamicLibName(&buffer, &target, "zap"));
    }
}

test "names that do not fit the buffer" {
    var buffer: [8]u8 = undefined;
    const windows = try resolve("x86_64-windows-gnu");
    const macos = try resolve("aarch64-macos");
    try std.testing.expectEqualStrings("tool.exe", try solution.exeName(&buffer, &windows, "tool"));
    try std.testing.expectError(error.NoSpaceLeft, solution.exeName(&buffer, &windows, "tools"));
    try std.testing.expectError(error.NoSpaceLeft, solution.dynamicLibName(&buffer, &macos, "zap"));
    try std.testing.expectError(error.NoSpaceLeft, solution.describe(&buffer, &macos));
}

test "describe shows architecture, OS, pointer width and byte order" {
    var buffer: [64]u8 = undefined;
    const cases = [_][2][]const u8{
        .{ "x86_64-linux-musl", "x86_64-linux 64-bit little-endian" },
        .{ "aarch64-macos", "aarch64-macos 64-bit little-endian" },
        .{ "wasm32-wasi", "wasm32-wasi 32-bit little-endian" },
        .{ "x86-windows-gnu", "x86-windows 32-bit little-endian" },
        .{ "powerpc-linux-musl", "powerpc-linux 32-bit big-endian" },
        .{ "s390x-linux-gnu", "s390x-linux 64-bit big-endian" },
    };
    for (cases) |case| {
        const target = try resolve(case[0]);
        try std.testing.expectEqualStrings(case[1], try solution.describe(&buffer, &target));
    }
}

test "buildInfo reports the current compilation" {
    const info = solution.buildInfo();
    try std.testing.expectEqual(builtin.optimize, info.optimize);
    try std.testing.expectEqual(builtin.optimize == .debug or builtin.optimize == .safe, info.safety_checks);
    try std.testing.expect(info.is_test);
    try std.testing.expectEqual(builtin.single_threaded, info.single_threaded);
    try std.testing.expectEqual(builtin.link_libc, info.link_libc);
}

test "pageSize depends on the compilation target" {
    const expected: usize = if (builtin.target.cpu.arch == .aarch64 and builtin.target.os.tag.isDarwin()) 16384 else 4096;
    try std.testing.expectEqual(expected, solution.pageSize());
}
