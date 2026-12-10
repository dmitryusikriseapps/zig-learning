const std = @import("std");
const Allocator = std.mem.Allocator;

/// Binary search tree of distinct `i32` values in heap-allocated nodes.
pub const Tree = struct {
    root: ?*Node = null,

    /// A tree node; smaller values go left, larger values go right.
    pub const Node = struct {
        value: i32,
        left: ?*Node = null,
        right: ?*Node = null,
    };

    /// Frees every node and leaves the tree empty.
    pub fn deinit(self: *Tree, gpa: Allocator) void {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Adds `value` and returns `true`, or returns `false` when it is already present.
    pub fn insert(self: *Tree, gpa: Allocator, value: i32) Allocator.Error!bool {
        _ = self;
        _ = gpa;
        _ = value;
        @panic("TODO");
    }

    /// Returns whether `value` is in the tree.
    pub fn contains(self: *const Tree, value: i32) bool {
        _ = self;
        _ = value;
        @panic("TODO");
    }

    /// Returns the number of nodes on the longest path from the root to a leaf.
    pub fn height(self: *const Tree) usize {
        _ = self;
        @panic("TODO");
    }

    /// Returns a caller-owned ascending slice of all values.
    pub fn toSortedSlice(self: *const Tree, gpa: Allocator) Allocator.Error![]i32 {
        _ = self;
        _ = gpa;
        @panic("TODO");
    }

    /// Returns a balanced tree of the strictly ascending `values`.
    pub fn fromSorted(gpa: Allocator, values: []const i32) Allocator.Error!Tree {
        _ = gpa;
        _ = values;
        @panic("TODO");
    }
};

/// An integer expression; operands are pointers to other expressions.
pub const Expr = union(enum) {
    number: i64,
    negate: *const Expr,
    add: Pair,
    subtract: Pair,
    multiply: Pair,
    divide: Pair,
    /// The value of `left`, or of `right` when `left` fails with `error.DivisionByZero`.
    fallback: Pair,

    /// The two operands of a binary expression.
    pub const Pair = struct {
        left: *const Expr,
        right: *const Expr,
    };
};

/// Errors of `eval`.
pub const EvalError = error{ DivisionByZero, Overflow };

/// Returns the value of `expr`.
pub fn eval(expr: *const Expr) EvalError!i64 {
    _ = expr;
    @panic("TODO");
}

/// Returns a caller-owned deep copy of `expr`.
pub fn clone(gpa: Allocator, expr: *const Expr) Allocator.Error!*Expr {
    _ = gpa;
    _ = expr;
    @panic("TODO");
}

/// Frees `expr` and every expression below it.
pub fn destroy(gpa: Allocator, expr: *const Expr) void {
    _ = gpa;
    _ = expr;
    @panic("TODO");
}
