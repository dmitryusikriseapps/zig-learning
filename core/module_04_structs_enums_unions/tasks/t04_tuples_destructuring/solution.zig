const math = @import("std").math;

/// Returns the two elements of `pair` in reverse order.
pub fn swap(pair: struct { u8, u8 }) struct { u8, u8 } {
    const x, const y = pair;

    return .{
        y,
        x,
    };
}

/// Returns `a` and `b` in ascending order.
pub fn sortPair(a: i32, b: i32) struct { i32, i32 } {
    return if (a > b) .{ b, a } else .{ a, b };
}

/// Returns hours, minutes and seconds of `total_seconds`.
pub fn splitDuration(total_seconds: u32) struct { u32, u6, u6 } {
    const hours = total_seconds / 3600;
    const remaining = total_seconds % 3600;
    const minutes: u6 = @intCast(remaining / 60);
    const seconds: u6 = @intCast(remaining % 60);

    return .{
        hours,
        minutes,
        seconds,
    };
}

/// Returns the total number of seconds of hours, minutes and seconds.
pub fn joinDuration(parts: struct { u32, u6, u6 }) u64 {
    const hours, const minutes, const seconds = parts;

    return @as(u64, hours) * 3600 + @as(u64, minutes) * 60 + seconds;
}

/// Returns the smallest and largest element of `values`.
pub fn minMax(values: []const i32) error{Empty}!struct { i32, i32 } {
    if (values.len == 0) {
        return error.Empty;
    }

    var min: i32 = math.maxInt(i32);
    var max: i32 = math.minInt(i32);

    for (values) |v| {
        if (v < min) {
            min = v;
        }

        if (v > max) {
            max = v;
        }
    }

    return .{
        min,
        max,
    };
}
