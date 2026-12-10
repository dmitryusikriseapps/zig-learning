//! Sample titles and their slugs, used only by the tests.

pub const Title = struct {
    text: []const u8,
    slug: []const u8,
};

pub const titles = [_]Title{
    .{ .text = "Hello, World!", .slug = "hello-world" },
    .{ .text = "  Zig  is   fun  ", .slug = "zig-is-fun" },
    .{ .text = "C++ & Rust", .slug = "c-rust" },
    .{ .text = "2026: A Year", .slug = "2026-a-year" },
    .{ .text = "", .slug = "" },
};
