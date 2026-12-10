//! Triggers safety checks on request, to show how a custom panic handler reports them.

const std = @import("std");

// TODO: declare the public `panic` namespace that sends every panic to `handlePanic`.

/// Whether `handlePanic` also writes a stack trace, set from `CRASH_TRACE` in `main`.
var show_trace = false;

/// Writes `crash: <msg>`, and a stack trace when `show_trace` is set, then exits with code 70.
fn handlePanic(msg: []const u8, first_trace_addr: ?usize) noreturn {
    _ = msg;
    _ = first_trace_addr;
    // TODO: write the message, and a stack trace when `show_trace` is set, then exit with code 70.
    std.process.abort();
}

/// Returns `n + 1`.
fn overflow(n: u8) u8 {
    _ = n;
    @panic("TODO");
}

/// Returns element `i` of `.{ 10, 20, 30 }`.
fn index(i: usize) u8 {
    _ = i;
    @panic("TODO");
}

/// Returns the payload of `value`.
fn unwrapNull(value: ?u8) u8 {
    _ = value;
    @panic("TODO");
}

/// Returns `n` as a `u8`.
fn cast(n: u32) u8 {
    _ = n;
    @panic("TODO");
}

/// Returns `n` for even numbers and asserts that odd numbers don't occur.
fn even(n: u32) u32 {
    _ = n;
    @panic("TODO");
}

/// Returns `n` or the error `error.NotFound` for 0.
fn find(n: u32) error{NotFound}!u32 {
    if (n == 0) return error.NotFound;
    return n;
}

/// Returns the result of `find(n)` and asserts that it never fails.
fn unwrapError(n: u32) u32 {
    _ = n;
    @panic("TODO");
}

pub fn main(init: std.process.Init) !u8 {
    show_trace = init.environ_map.get("CRASH_TRACE") != null;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len < 2) {
        std.debug.print("usage: crash <scenario> [number]\n", .{});
        return 2;
    }
    const scenario = args[1];
    const number: u32 = if (args.len > 2) try std.fmt.parseInt(u32, args[2], 10) else 0;

    var stdout_buffer: [64]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const out = &stdout.interface;

    if (std.mem.eql(u8, scenario, "ok")) {
        try out.writeAll("ok\n");
    } else if (std.mem.eql(u8, scenario, "overflow")) {
        try out.print("{d}\n", .{overflow(@intCast(number))});
    } else if (std.mem.eql(u8, scenario, "index")) {
        try out.print("{d}\n", .{index(number)});
    } else if (std.mem.eql(u8, scenario, "null")) {
        try out.print("{d}\n", .{unwrapNull(if (number == 0) null else @intCast(number))});
    } else if (std.mem.eql(u8, scenario, "cast")) {
        try out.print("{d}\n", .{cast(number)});
    } else if (std.mem.eql(u8, scenario, "unreachable")) {
        try out.print("{d}\n", .{even(number)});
    } else if (std.mem.eql(u8, scenario, "unwrap")) {
        try out.print("{d}\n", .{unwrapError(number)});
    } else if (std.mem.eql(u8, scenario, "panic")) {
        std.debug.panic("gave up after {d} attempts", .{number});
    } else if (std.mem.eql(u8, scenario, "trap")) {
        @trap();
    } else if (std.mem.eql(u8, scenario, "fail")) {
        return error.Failed;
    } else {
        std.debug.print("unknown scenario: {s}\n", .{scenario});
        return 2;
    }
    try out.flush();
    return 0;
}
