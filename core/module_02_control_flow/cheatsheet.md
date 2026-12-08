# Module 02 cheat sheet: Control Flow

Zig 0.17.1 · [Language reference](https://ziglang.org/documentation/0.17.1/)

## if and blocks

```zig
const s: i8 = if (n < 0) -1 else if (n == 0) 0 else 1; // `if` is an expression; there is no `?:`
if (done) count += 1 else count = 0; // braces are optional around single statements
{
    const tmp: u8 = 1; // a block scopes its locals
    _ = tmp;
}
```

- A condition must be a `bool`: `if (n)` on an int doesn't compile, so write `n != 0`.
- An `if` used as a value needs an `else`.
- With a runtime condition, branches that are bare literals fail:
  `value with comptime-only type 'comptime_int' depends on runtime control flow`. Give the result a
  type. The same applies to `switch`.

## switch

```zig
const class: u8 = switch (status) {
    100...199 => 'i', // `...`: both ends included
    200, 201, 204 => 's', // a list of values
    300...399, 400 => 'r', // ranges and values mix
    500...599 => |code| if (code == 503) 'b' else 'e', // |code| captures the matched value
    else => '?', // needed unless every value of the type is covered
};
```

- No fallthrough. A prong with several statements is a labeled block:
  `0 => blk: { …; break :blk value; }`.
- Exhaustive: if values are missing and there's no `else`, the error is
  `switch must handle all possibilities`. A `u2` switch can list `0...3` instead.
- Overlapping cases fail with `duplicate switch value`. Case values must be comptime-known.
- It works on `bool` (`true =>`, `false =>`) and on char literals (`'a'...'z' =>`).
- `else => unreachable` states that other values can't happen.

## Loops

```zig
while (i < n) : (i += 1) {} // `: (…)` runs after each iteration and on `continue`
while (true) {} // leave with `break` or `return`
for (0..n) |i| {} // i is usize; n is excluded
for (items, 0..) |item, i| {} // with an index
for (xs, ys) |x, y| {} // in lock-step over several sequences
for (0..3) |_| {} // discard the capture
const found = for (items) |item| {
    if (item > limit) break item; // `break` gives the loop a value
} else 0; // `else` runs when the loop ends without `break`; `while` has it too
```

- Ranges: `a..b` in `for` excludes `b`, while `a...b` in `switch` includes it.
- Parameters are immutable. To count one down, copy it first: `var left = n;`.
- Captures are immutable copies: assigning to one gives `cannot assign to constant`. An unused one
  is `unused capture`, so use `_`.
- `for (xs, ys)` with unequal lengths panics: `for loop over objects with non-equal lengths`.
- `for (a..b)` with `a > b` panics with `integer overflow`. A lone `for (0..)` doesn't compile.
- `for (1..n + 1)` computes `n + 1` in `n`'s type, so a `u5` overflows at 31. Widen it first:
  `@as(usize, n) + 1`.

## Labels

```zig
const v: u32 = blk: { // a labeled block is an expression
    const base: u32 = 40;
    break :blk base + 2;
};
outer: for (0..h) |y| {
    for (0..w) |x| {
        if (x == y) continue :outer; // next iteration of the outer loop
        if (x > y) break :outer; // leave both loops
    }
}
const steps: u8 = sw: switch (start) { // labeled switch
    0 => count,
    else => |s| {
        count += 1;
        continue :sw s - 1; // dispatch again with a new value
    },
};
```

- In a labeled switch, `continue :sw value` jumps to the prong for `value`, and `break :sw value`
  leaves with a result. `continue :sw` needs a value.
- A labeled block used as a value must `break` on every path. Falling off the end gives `void`:
  `expected type 'u8', found 'void'`.
- Unused labels are compile errors (`unused for loop label`).

## defer

```zig
{
    defer log(1);
    defer log(2);
    log(3);
} // logs 3, 2, 1: defers run in reverse order at scope exit
```

- Scope exit is the end of a block, of each loop iteration, or of the function, including every
  `return`.
- Only defers already reached run: a `return` before a `defer` skips it.
- The expression is evaluated at exit, so it sees the latest values of the variables it reads.
- `return` inside a defer doesn't compile. `errdefer`, which runs only on an error, comes in
  module 03.

## unreachable, noreturn, @panic

```zig
if (b == 0) unreachable; // asserts a precondition the caller guarantees
fn fail() noreturn {
    @panic("message"); // panics with `message`
}
const v = if (ok) x else return 0; // `return` is noreturn, so it fits any branch type
```

- `unreachable` panics with `reached unreachable code` in Debug and ReleaseSafe. In ReleaseFast it's
  undefined behavior, which the optimizer relies on. Use it for promises, not for error handling.
- `noreturn` is the type of `return`, `break`, `continue`, `unreachable`, `@panic` and an endless
  `while (true) {}`. It coerces to every type.

## Slices, strings and chars in signatures

The task stubs already pass these around; they're covered fully in module 05.

```zig
fn total(xs: []const i32) i64 // a read-only view: pointer and length
xs.len // usize
xs[i] // bounds-checked
total(&.{ 1, 2, 3 }) // slice literal, as used in tests
"abc" // coerces to []const u8
'a'   '\n'   '\x41'   '\u{1F600}' // code points of type comptime_int
```

- An out-of-range index panics: `index out of bounds: index 5, len 2`.
- A char literal fits in a `u8` only when its value is below 256, so `c - 'a'` is plain `u8`
  arithmetic.
