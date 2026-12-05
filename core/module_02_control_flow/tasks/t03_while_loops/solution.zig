const math = @import("std").math;

/// Returns the sum of the decimal digits of `value`.
pub fn digitSum(value: u64) u32 {
    var value_copy: u64 = value;
    var sum: u32 = 0;

    while (value_copy > 0) {
        const digit: u32 = @intCast(value_copy % 10);
        sum += digit;
        value_copy = value_copy / 10;
    }

    return sum;
}

/// Returns the greatest common divisor of `a` and `b`.
pub fn gcd(a: u64, b: u64) u64 {
    if (a == 0 and b != 0) {
        return b;
    } else if (a != 0 and b == 0) {
        return a;
    } else if (a == 0 and b == 0) {
        return 0;
    }

    var a_copy: u64 = a;
    var b_copy: u64 = b;

    while (b_copy != 0) {
        const b_copy_next: u64 = a_copy % b_copy;
        a_copy = b_copy;
        b_copy = b_copy_next;
    }

    return a_copy;
}

/// Returns the number of Collatz steps needed to reach `1` from `start`. Callers guarantee `start >= 1`.
pub fn collatzSteps(start: u64) u32 {
    var current: u64 = start;
    var steps: u32 = 0;

    while (current != 1) {
        if (current % 2 == 0) {
            current = current / 2;
        } else {
            current = 3 * current + 1;
        }

        steps += 1;
    }

    return steps;
}

/// Returns `value` with its decimal digits reversed.
pub fn reverseDigits(value: u32) u64 {
    var value_copy: u32 = value;
    var reversed: u64 = 0;

    while (value_copy > 0) {
        const digit: u32 = @intCast(value_copy % 10);
        reversed = reversed * 10 + digit;
        value_copy = value_copy / 10;
    }

    return reversed;
}
