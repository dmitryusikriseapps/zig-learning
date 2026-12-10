//! Evaluation of integer expressions in reverse Polish notation.

const std = @import("std");
const intmath = @import("intmath");

/// Errors of `evaluate`.
pub const Error = error{ Empty, InvalidToken, StackUnderflow, StackOverflow, TrailingValues } || intmath.Error;

/// The most values `evaluate` keeps on its stack.
pub const max_depth = 32;

/// Evaluates space-separated integers and the operators `+`, `-`, `*` and `/` in reverse Polish
/// notation, with checked arithmetic.
pub fn evaluate(expression: []const u8) Error!i64 {
    var stack: [max_depth]i64 = undefined;
    var depth: usize = 0;
    var tokens = std.mem.tokenizeScalar(u8, expression, ' ');
    while (tokens.next()) |token| {
        if (token.len == 1 and std.mem.findScalar(u8, "+-*/", token[0]) != null) {
            if (depth < 2) return error.StackUnderflow;
            const a = stack[depth - 2];
            const b = stack[depth - 1];
            stack[depth - 2] = try switch (token[0]) {
                '+' => intmath.add(a, b),
                '-' => intmath.sub(a, b),
                '*' => intmath.mul(a, b),
                else => intmath.div(a, b),
            };
            depth -= 1;
        } else {
            if (depth == max_depth) return error.StackOverflow;
            stack[depth] = std.fmt.parseInt(i64, token, 10) catch return error.InvalidToken;
            depth += 1;
        }
    }
    return switch (depth) {
        0 => error.Empty,
        1 => stack[0],
        else => error.TrailingValues,
    };
}

test evaluate {
    try std.testing.expectEqual(@as(i64, 20), try evaluate("2 3 + 4 *"));
    try std.testing.expectEqual(@as(i64, -2), try evaluate("7 -3 /"));
    try std.testing.expectError(error.Empty, evaluate("  "));
    try std.testing.expectError(error.StackUnderflow, evaluate("1 +"));
    try std.testing.expectError(error.TrailingValues, evaluate("1 2"));
    try std.testing.expectError(error.InvalidToken, evaluate("1 x +"));
    try std.testing.expectError(error.DivisionByZero, evaluate("1 0 /"));
}
