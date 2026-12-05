/// Returns the sum of every integer in `start..end`, or `0` when `start >= end`.
pub fn sumRange(start: u32, end: u32) u64 {
    if (start >= end) {
        return 0;
    }
    
    var sum: u64 = 0;
    
    for (start..end) |v| {
       sum += v; 
    }

    return sum;
}

/// Returns how many integers in `1...limit` are divisible by `divisor`. Callers guarantee `divisor != 0`.
pub fn countMultiples(limit: u32, divisor: u32) u32 {
    var count: u32 = 0;

    for (1..limit + 1) |v| {
        if (v % divisor == 0) {
            count += 1;
        }
    }

    return count;
}

/// Returns `n!`. Callers guarantee `n <= 20`.
pub fn factorial(n: u5) u64 {
    if (n == 0 or n == 1) {
        return 1;
    }

    var fact: u64 = 1;

    for (1..n + 1) |v| {
        fact *= v;
    }

    return fact;
}

/// Returns the sum of the squares of `1...n`.
pub fn sumOfSquares(n: u32) u64 {
    var sum: u64 = 0;

    for (1..n + 1) |v| {
        sum += v * v;
    }

    return sum;
}
