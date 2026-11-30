const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "join places the separator between parts" {
    const text = try solution.join(gpa, &.{ "a", "bc", "def" }, ", ");
    defer gpa.free(text);
    try std.testing.expectEqualStrings("a, bc, def", text);
}

test "join with one part has no separator" {
    const text = try solution.join(gpa, &.{"only"}, "-");
    defer gpa.free(text);
    try std.testing.expectEqualStrings("only", text);
}

test "join keeps empty parts" {
    const text = try solution.join(gpa, &.{ "", "x", "" }, "/");
    defer gpa.free(text);
    try std.testing.expectEqualStrings("/x/", text);
}

test "join of no parts is empty" {
    const text = try solution.join(gpa, &.{}, "-");
    defer gpa.free(text);
    try std.testing.expectEqualStrings("", text);
}

test "join reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.join(std.testing.failing_allocator, &.{ "a", "b" }, " "));
}

test "initials takes first bytes" {
    const text = try solution.initials(gpa, &.{ "portable", "network", "graphics" });
    defer gpa.free(text);
    try std.testing.expectEqualStrings("png", text);
}

test "initials skips empty parts" {
    const text = try solution.initials(gpa, &.{ "", "zig", "", "is", "" });
    defer gpa.free(text);
    try std.testing.expectEqualStrings("zi", text);
}

test "initials of no parts is empty" {
    const text = try solution.initials(gpa, &.{});
    defer gpa.free(text);
    try std.testing.expectEqualStrings("", text);
}

test "initials reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.initials(std.testing.failing_allocator, &.{"a"}));
}

test "duplicateAll copies every part" {
    var source = [_]u8{ 'o', 'n', 'e' };
    const copies = try solution.duplicateAll(gpa, &.{ &source, "two", "" });
    defer solution.freeAll(gpa, copies);
    source[0] = 'x';
    try std.testing.expectEqual(@as(usize, 3), copies.len);
    try std.testing.expectEqualStrings("one", copies[0]);
    try std.testing.expectEqualStrings("two", copies[1]);
    try std.testing.expectEqualStrings("", copies[2]);
}

test "duplicateAll copies are mutable" {
    const copies = try solution.duplicateAll(gpa, &.{"abc"});
    defer solution.freeAll(gpa, copies);
    copies[0][0] = 'A';
    try std.testing.expectEqualStrings("Abc", copies[0]);
}

test "duplicateAll of no parts is empty" {
    const copies = try solution.duplicateAll(gpa, &.{});
    defer solution.freeAll(gpa, copies);
    try std.testing.expectEqual(@as(usize, 0), copies.len);
}

test "duplicateAll frees earlier copies when a later allocation fails" {
    var fail_index: usize = 0;
    while (fail_index < 4) : (fail_index += 1) {
        var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = fail_index });
        try std.testing.expectError(error.OutOfMemory, solution.duplicateAll(failing.allocator(), &.{ "a", "b", "c" }));
        try std.testing.expectEqual(failing.allocated_bytes, failing.freed_bytes);
    }
}
