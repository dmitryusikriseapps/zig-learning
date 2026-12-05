/// Returns the number of primes below `limit`.
pub fn countPrimesBelow(limit: u32) u32 {
    if (limit < 2) {
        return 0;
    }

    var count: u32 = 0;

    outer: for (2..limit) |n| {
        for (2..n) |d| {
            if (n % d == 0) {
                continue :outer;
            }
        }

        count += 1;
    }

    return count;
}

/// Returns the index `i` of the first pair `i < j` with `values[i] + values[j] == target`, or `values.len` when none exists.
pub fn firstPairStart(values: []const i32, target: i32) usize {
    var start: usize = values.len;

    outer: for (values, 0..) |iv, i| {
        for (i + 1..values.len) |j| {
            if (@as(i64, iv) + values[j] == target) {
                start = i;
                break :outer;
            }
        }
    }

    return start;
}

/// Returns the number of rows that contain no `0`.
pub fn countRowsWithoutZero(rows: []const []const i32) usize {
    var count: usize = 0;

    outer: for (rows) |r| {
        for (r) |v| {
            if (v == 0) {
                continue :outer;
            }
        }

        count += 1;
    }

    return count;
}
