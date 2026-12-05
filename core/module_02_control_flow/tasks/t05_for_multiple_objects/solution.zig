const math = @import("std").math;

/// Returns the sum of `a[i] * b[i]`. Callers guarantee `a.len == b.len`.
pub fn dotProduct(a: []const i32, b: []const i32) i64 {
    var sum: i64 = 0;

    for (a, b) |av, bv| {
        sum += @as(i64, av) * bv;
    }

    return sum;
}

/// Returns the number of positions where `a` and `b` differ. Callers guarantee `a.len == b.len`.
pub fn hammingDistance(a: []const u8, b: []const u8) usize {
    var distance: usize = 0;

    for (a, b) |av, bv| {
        if (av != bv) {
            distance += 1;
        }
    }

    return distance;
}

/// Returns the sum of `values[i] * (i + 1)`.
pub fn weightedSum(values: []const u32) u64 {
    var sum: u64 = 0;

    for (values, 0..) |v, i| {
        sum += @as(u64, v) * (i + 1);
    }

    return sum;
}

/// Returns the index of the first occurrence of the largest value. Callers guarantee `values.len > 0`.
pub fn indexOfMax(values: []const i32) usize {
    var index: usize = 0;
    var max: i32 = math.minInt(i32);

    for (values, 0..) |v, i| {
        if (v > max) {
            max = v;
            index = i;
        }
    }

    return index;
}

/// Returns the number of indices `i >= 1` where `values[i] > values[i - 1]`.
pub fn countIncreases(values: []const i32) usize {
    var count: usize = 0;

    for (values, 0..) |v, i| {
        if (i > 0 and v > values[i - 1]) {
            count += 1;
        }
    }

    return count;
}
