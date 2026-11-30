const std = @import("std");
const solution = @import("solution.zig");

fn expectState(files: u32, bytes: u64) !void {
    try std.testing.expectEqual(files, solution.open_files);
    try std.testing.expectEqual(bytes, solution.reserved_bytes);
}

test "reset restores the initial state" {
    solution.open_files = 3;
    solution.reserved_bytes = 100;
    solution.max_open_files = 1;
    solution.capacity_bytes = 1;
    solution.reset();
    try expectState(0, 0);
    try std.testing.expectEqual(@as(u32, 4), solution.max_open_files);
    try std.testing.expectEqual(@as(u64, 1024), solution.capacity_bytes);
}

test "openFile and closeFile track open files" {
    solution.reset();
    try solution.openFile();
    try solution.openFile();
    try expectState(2, 0);
    solution.closeFile();
    try expectState(1, 0);
}

test "openFile reports too many files" {
    solution.reset();
    solution.max_open_files = 1;
    try solution.openFile();
    try std.testing.expectError(error.TooManyFiles, solution.openFile());
    try expectState(1, 0);
}

test "reserve and release track reserved bytes" {
    solution.reset();
    try solution.reserve(1000);
    try solution.reserve(24);
    try expectState(0, 1024);
    solution.release(1000);
    try expectState(0, 24);
}

test "reserve reports out of space" {
    solution.reset();
    try solution.reserve(1000);
    try std.testing.expectError(error.OutOfSpace, solution.reserve(25));
    try expectState(0, 1000);
}

test "openAndReserve acquires both resources" {
    solution.reset();
    try solution.openAndReserve(100);
    try expectState(1, 100);
}

test "openAndReserve rolls back the file on out of space" {
    solution.reset();
    try std.testing.expectError(error.OutOfSpace, solution.openAndReserve(2000));
    try expectState(0, 0);
}

test "openAndReserve reports too many files" {
    solution.reset();
    solution.max_open_files = 0;
    try std.testing.expectError(error.TooManyFiles, solution.openAndReserve(1));
    try expectState(0, 0);
}

test "openMany acquires every resource" {
    solution.reset();
    try solution.openMany(4, 256);
    try expectState(4, 1024);
}

test "openMany with zero count changes nothing" {
    solution.reset();
    try solution.openMany(0, 2000);
    try expectState(0, 0);
}

test "openMany rolls back after too many files" {
    solution.reset();
    try solution.openAndReserve(10);
    try std.testing.expectError(error.TooManyFiles, solution.openMany(4, 10));
    try expectState(1, 10);
}

test "openMany rolls back after out of space" {
    solution.reset();
    try std.testing.expectError(error.OutOfSpace, solution.openMany(3, 400));
    try expectState(0, 0);
}
