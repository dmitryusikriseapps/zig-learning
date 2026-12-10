# T13: Recursive Tree

## Description

Build, walk and free a binary search tree and an expression tree with recursive types and recursive
functions.

## Requirements

- A type cannot contain itself by value (its size would be infinite), only through pointers:
  `Tree.Node` links its children as `?*Node`, and the tagged union `Expr` points to its operands
  with `*const Expr`. Functions on these types recurse on the children, with an empty child (`null`)
  or a `.number` as the base case. Each call uses stack memory, so the depth of the recursion is the
  height of the tree.
- A recursive function that cannot fail, or only propagates errors with `try`, may use an inferred
  error set (`!T`). It may not when it inspects the errors of its own recursive call
  (`catch |err| switch (err)` gives "uses its own inferred error set") or when two functions with
  inferred error sets call each other ("dependency loop"): the set is still being inferred while the
  body needs it. Such functions declare their error set explicitly, as `eval` does with `EvalError`;
  give your recursive helpers an explicit set such as `Allocator.Error` too.
- `Tree` has the field `root: ?*Node = null`; every node is allocated with `create` from the `gpa`
  passed to the tree's functions, and smaller values go to the left subtree, larger values to the
  right.
- `deinit(self: *Tree, gpa: Allocator) void` frees every node recursively and leaves the tree empty,
  so calling it again does nothing.
- `insert(self: *Tree, gpa: Allocator, value: i32) Allocator.Error!bool` adds `value` as a new leaf
  in its search-tree position and returns `true`, or returns `false` without allocating when `value`
  is already present. On `error.OutOfMemory`, the tree is unchanged.
- `contains(self: *const Tree, value: i32) bool` returns whether `value` is in the tree.
- `height(self: *const Tree) usize` returns the number of nodes on the longest path from the root to
  a leaf: `0` for an empty tree, `1` for a single node.
- `toSortedSlice(self: *const Tree, gpa: Allocator) Allocator.Error![]i32` returns a caller-owned
  ascending slice of all values, collected by a recursive in-order traversal (left subtree, node,
  right subtree) that appends to an `std.ArrayList(i32)`.
- `fromSorted(gpa: Allocator, values: []const i32) Allocator.Error!Tree` returns a balanced tree of
  `values`, which callers guarantee is strictly ascending: the root holds `values[values.len / 2]`,
  and its left and right subtrees are built the same way from the values before and after it. No
  values give an empty tree.
- `toSortedSlice` and `fromSorted` return `error.OutOfMemory` when an allocation fails and leak
  nothing, including the nodes built before the failure.
- `eval(expr: *const Expr) EvalError!i64` returns the value of `expr`, evaluating the left operand
  before the right one and returning the first error. `.negate` negates its operand, `.add`,
  `.subtract` and `.multiply` combine both operands, and `.divide` divides `left` by `right`,
  truncating toward zero. A zero divisor returns `error.DivisionByZero`; a result that does not fit
  in `i64` (including negating or dividing `minInt(i64)` by `-1`) returns `error.Overflow`.
- `.fallback` evaluates to the value of `left`, or to the value of `right` when `left` fails with
  `error.DivisionByZero`. `error.Overflow` from `left` and every error from `right` are returned.
- `clone(gpa: Allocator, expr: *const Expr) Allocator.Error!*Expr` returns a deep copy of `expr` in
  which every expression is a new allocation from `gpa`; the caller frees it with `destroy`. It
  returns `error.OutOfMemory` when an allocation fails and leaks nothing.
- `destroy(gpa: Allocator, expr: *const Expr) void` frees `expr` and every expression below it, all
  of which were allocated with `gpa`.

## Docs

- [Recursion](https://ziglang.org/documentation/0.17.1/#Recursion)
- [Inferred Error Sets](https://ziglang.org/documentation/0.17.1/#Inferred-Error-Sets)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [std.mem.Allocator.create](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.create)
- [std.mem.Allocator.destroy](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.destroy)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.math.add](https://ziglang.org/documentation/0.17.1/std/#std.math.add)
- [std.math.sub](https://ziglang.org/documentation/0.17.1/std/#std.math.sub)
- [std.math.mul](https://ziglang.org/documentation/0.17.1/std/#std.math.mul)
- [std.math.negate](https://ziglang.org/documentation/0.17.1/std/#std.math.negate)
- [std.math.divTrunc](https://ziglang.org/documentation/0.17.1/std/#std.math.divTrunc)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)

## Done When

- `zig build test -Dmodule=07 -Dtask=13` passes.
