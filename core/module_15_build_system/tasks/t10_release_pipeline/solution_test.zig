const std = @import("std");
const task_env = @import("task_env");

const gpa = std.testing.allocator;
const io = std.testing.io;
const project_dir = task_env.task_dir ++ "/project";

const Output = struct {
    stdout: []u8,
    stderr: []u8,

    fn deinit(self: Output) void {
        gpa.free(self.stdout);
        gpa.free(self.stderr);
    }
};

/// Runs `zig build <args>` in `project/`. Fails, showing the standard error of the build, when it
/// does not exit with code 0.
fn zigBuild(args: []const []const u8) !Output {
    var argv: std.ArrayList([]const u8) = .empty;
    defer argv.deinit(gpa);
    try argv.appendSlice(gpa, &.{ task_env.zig_exe, "build" });
    try argv.appendSlice(gpa, args);
    const result = try std.process.run(gpa, io, .{ .argv = argv.items, .cwd = .{ .path = project_dir } });
    const output: Output = .{ .stdout = result.stdout, .stderr = result.stderr };
    errdefer output.deinit();
    const ok = switch (result.term) {
        .exited => |code| code == 0,
        else => false,
    };
    if (!ok) {
        std.debug.print("zig build failed:\n{s}\n", .{result.stderr});
        return error.BuildFailed;
    }
    return output;
}

fn expectRun(args: []const []const u8, expected: []const u8) !void {
    const out = try zigBuild(args);
    defer out.deinit();
    try std.testing.expectEqualStrings(expected, out.stdout);
}

/// Reads an unsigned LEB128 number at `pos.*` and advances `pos`.
fn readLeb(bytes: []const u8, pos: *usize) !u32 {
    var result: u32 = 0;
    var shift: u5 = 0;
    while (true) {
        if (pos.* >= bytes.len) return error.Truncated;
        const byte = bytes[pos.*];
        pos.* += 1;
        result |= @as(u32, byte & 0x7f) << shift;
        if (byte & 0x80 == 0) return result;
        if (shift == 28) return error.TooLong;
        shift += 7;
    }
}

/// Returns the names of the functions that the WebAssembly module `bytes` exports, joined by spaces.
fn wasmFunctionExports(bytes: []const u8) ![]u8 {
    if (bytes.len < 8 or !std.mem.eql(u8, bytes[0..8], "\x00asm\x01\x00\x00\x00")) return error.NotWasm;
    var names: std.Io.Writer.Allocating = .init(gpa);
    defer names.deinit();
    var pos: usize = 8;
    while (pos < bytes.len) {
        const id = bytes[pos];
        pos += 1;
        const size = try readLeb(bytes, &pos);
        const end = pos + size;
        if (end > bytes.len) return error.Truncated;
        if (id == 7) {
            const count = try readLeb(bytes, &pos);
            for (0..count) |_| {
                const name_len = try readLeb(bytes, &pos);
                const name = bytes[pos..][0..name_len];
                pos += name_len;
                const kind = bytes[pos];
                pos += 1;
                _ = try readLeb(bytes, &pos);
                if (kind == 0) {
                    if (names.written().len > 0) try names.writer.writeByte(' ');
                    try names.writer.writeAll(name);
                }
            }
        }
        pos = end;
    }
    return names.toOwnedSlice();
}

test "the test step runs the calc and cli tests" {
    const out = try zigBuild(&.{ "test", "--summary", "all" });
    defer out.deinit();
    for ([_][]const u8{ "run test calc", "run test cli" }) |step| {
        if (std.mem.find(u8, out.stderr, step) == null) {
            std.debug.print("'{s}' is missing in the build summary:\n{s}\n", .{ step, out.stderr });
            return error.MissingTestStep;
        }
    }
    const hex = try zigBuild(&.{ "test", "-Dhex" });
    defer hex.deinit();
}

test "run evaluates expressions with the intmath dependency" {
    try expectRun(&.{ "run", "--", "2 3 + 4 *", "7 -3 /", "1 0 /", "9223372036854775807 1 +" },
        \\20
        \\-2
        \\error: DivisionByZero
        \\error: Overflow
        \\
    );
}

test "the version comes from build.zig.zon unless -Dversion is given" {
    try expectRun(&.{ "run", "--", "--version" }, "calc 1.4.0\n");
    try expectRun(&.{ "run", "-Dversion=2.0.0-rc1", "--", "--version" }, "calc 2.0.0-rc1\n");
}

test "-Dhex also prints hexadecimal results" {
    try expectRun(&.{ "run", "-Dhex", "--", "255", "6 7 *" }, "255 (0xff)\n42 (0x2a)\n");
    try expectRun(&.{ "run", "-Dhex=false", "--", "255" }, "255\n");
}

test "dist builds the release binaries and the WebAssembly module" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const prefix = try tmp.dir.realPathFileAlloc(io, ".", gpa);
    defer gpa.free(prefix);
    const out = try zigBuild(&.{ "dist", "--prefix", prefix });
    defer out.deinit();
    try std.testing.expectEqualStrings("", out.stdout);

    try std.testing.expectError(error.FileNotFound, tmp.dir.access(io, "bin", .{}));

    const linux = try tmp.dir.readFileAlloc(io, "dist/x86_64-linux-musl/calc", gpa, .limited(64 << 20));
    defer gpa.free(linux);
    try std.testing.expectEqualStrings("\x7fELF", linux[0..4]);
    try std.testing.expectEqual(@as(u16, 62), std.mem.readInt(u16, linux[18..20], .little));
    try std.testing.expect(std.mem.find(u8, linux, ".debug_info") == null);

    const macos = try tmp.dir.readFileAlloc(io, "dist/aarch64-macos/calc", gpa, .limited(64 << 20));
    defer gpa.free(macos);
    try std.testing.expectEqual(@as(u32, 0xfeedfacf), std.mem.readInt(u32, macos[0..4], .little));
    try std.testing.expectEqual(@as(u32, 0x0100000c), std.mem.readInt(u32, macos[4..8], .little));

    const wasm = try tmp.dir.readFileAlloc(io, "web/calc.wasm", gpa, .limited(64 << 20));
    defer gpa.free(wasm);
    const exports = try wasmFunctionExports(wasm);
    defer gpa.free(exports);
    var names = std.mem.tokenizeScalar(u8, exports, ' ');
    var count: usize = 0;
    while (names.next()) |name| : (count += 1) {
        if (!std.mem.eql(u8, name, "calc_eval") and !std.mem.eql(u8, name, "calc_input")) {
            std.debug.print("unexpected function export '{s}'\n", .{name});
            return error.UnexpectedExport;
        }
    }
    try std.testing.expectEqual(@as(usize, 2), count);
    try std.testing.expect(wasm.len < 16 * 1024);
}
