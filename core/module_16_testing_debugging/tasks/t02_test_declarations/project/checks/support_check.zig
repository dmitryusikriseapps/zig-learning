//! Run with `zig test` by the task tests: uses `duration.test_support` from another module.

const std = @import("std");
const duration = @import("duration");

test "expectRoundTrip accepts durations that round trip" {
    try duration.test_support.expectRoundTrip(0);
    try duration.test_support.expectRoundTrip(3661);
    try duration.test_support.expectRoundTrip(std.math.maxInt(u64));
}
