/// Returns the sum of the decimal digits of `value`.
pub fn digitSum(value: u64) u32 {
    var value_copy = value;
    var sum: u32 = 0;

    while (value_copy > 0) : (value_copy /= 10) {
        sum += @intCast(value_copy % 10);
    }

    return sum;
}

/// Returns the greatest common divisor of `a` and `b`.
pub fn gcd(a: u64, b: u64) u64 {
    var a_copy = a;
    var b_copy = b;

    while (b_copy != 0) {
        const b_copy_next = a_copy % b_copy;
        a_copy = b_copy;
        b_copy = b_copy_next;
    }

    return a_copy;
}

/// Returns the number of Collatz steps needed to reach `1` from `start`. Callers guarantee `start >= 1`.
pub fn collatzSteps(start: u64) u32 {
    var current = start;
    var steps: u32 = 0;

    while (current != 1) : (steps += 1) {
        current = if (current % 2 == 0) current / 2 else 3 * current + 1;
    }

    return steps;
}

/// Returns `value` with its decimal digits reversed.
pub fn reverseDigits(value: u32) u64 {
    var value_copy = value;
    var reversed: u64 = 0;

    while (value_copy > 0) : (value_copy /= 10) {
        reversed = reversed * 10 + value_copy % 10;
    }

    return reversed;
}
