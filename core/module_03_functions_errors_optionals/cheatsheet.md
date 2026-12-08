# Module 03 cheat sheet: Functions, Errors and Optionals

Zig 0.17.1 · [Language reference](https://ziglang.org/documentation/0.17.1/)

## Functions

```zig
fn scale(x: u32, factor: u32) u32 {
    var result = x; // parameters are immutable: copy one into a var to change it
    result *|= factor;
    return result;
}
```

- Ints, floats and bools are copied. Structs and arrays (modules 04, 05) may be passed by value or
  by reference, whichever the compiler finds faster, which is why parameters can't be assigned.
- A function can call itself directly. Two functions with inferred error sets (`!T`) that call each
  other fail with `dependency loop`; give one of them an explicit error set.

## Error sets

```zig
const ReadError = error{ EndOfStream, Timeout }; // like an enum whose names are global
const ParseError = error{ InvalidCharacter, Overflow };
const LoadError = ReadError || ParseError; // merge
error.Timeout == ReadError.Timeout // true: one name is one value across the program
const any: anyerror = err; // the global error set: every error in the program
@errorName(err) // "Timeout"
```

- A subset coerces to a superset. The reverse fails: `not a member of destination error set`.
- `err == error.Typo` compiles and is always false. A `switch` prong `error.Typo =>` doesn't
  compile, so prefer `switch` when the set is known.
- Avoid `anyerror` in signatures: the compiler can no longer check that a `switch` covers every
  error.

## Error unions and try

```zig
fn withdraw(balance: u32, amount: u32) error{InsufficientFunds}!u32 {
    if (amount > balance) return error.InsufficientFunds; // an error coerces to E!T
    return balance - amount; // so does a payload
}
fn pay(balance: u32, price: u32, fee: u32) !u32 { // inferred: error{InsufficientFunds}
    const rest = try withdraw(balance, price); // on error, return it to the caller
    return try withdraw(rest, fee); // `try x` is `x catch |e| return e`
}
```

- An error union can't be ignored: `f();` and `_ = f();` don't compile. Use `try`, `catch` or `if`.
- `try` works only where the return type is an error union, including `test` blocks: otherwise
  `function cannot return an error`.
- The payload isn't usable until unwrapped: `withdraw(b, n) + 1` doesn't compile.
- `!T` infers the set from every `return error.X` and `try` in the body. A single `error.X` is a
  one-member set.
- In Debug, an error returned from a test or `main` prints an error return trace: every `try` it
  passed through, not a stack trace.

## catch

```zig
const a = withdraw(b, n) catch 0; // default: must have the payload type, or be noreturn
const c = withdraw(b, n) catch |err| blk: { // the error, for logic
    log(err);
    break :blk 0;
};
const d = withdraw(b, n) catch unreachable; // asserts success
const o: ?u32 = withdraw(b, n) catch null; // an error becomes null
close() catch {}; // ignore the error of an E!void
```

- `catch unreachable` on an error panics in Debug and ReleaseSafe with
  `attempt to unwrap error: InsufficientFunds`.
- `catch {}` works only on `E!void`. For other payloads the block must give a value.

## Switching on errors

```zig
const code: u8 = switch (err) { // no `else`: a new error in the set breaks the build here
    error.Timeout, error.EndOfStream => 1,
    error.InvalidCharacter => 2,
    error.Overflow => 3,
};
const v = load() catch |err| switch (err) {
    error.Timeout, error.EndOfStream => 0, // handle some errors
    else => |e| return e, // and pass on the rest: `e` has the narrower set ParseError
};
```

- A missing error without `else` fails with `switch must handle all possibilities`.
- A prong listing several errors can capture too: `error.A, error.B => |e| return e`.

## errdefer

```zig
fn openPair() !void {
    try openA();
    errdefer closeA(); // runs only if the function returns an error after this point
    try openB();
}
```

- Same rules as `defer`: reverse order, interleaved with `defer`s, only the ones already reached.
- An `errdefer` after the last fallible statement can never run.
- An `errdefer` in a loop body only covers its own iteration. When iteration 3 fails, iterations 1
  and 2 are not undone. Count them and undo them in an `errdefer` before the loop.
- `errdefer |err|` from older Zig versions doesn't parse in 0.17.1.

## Optionals

```zig
var cached: ?u32 = null; // any type can be optional
cached = 42; // the payload coerces to ?T
const v = cached orelse 0; // default
const w = cached orelse return error.NotCached; // or leave the function
const x = cached.?; // `orelse unreachable`: null panics with `attempt to use null value`
cached == null   cached == 42 // comparisons work without unwrapping
```

- `?u32` isn't a `u32`: arithmetic and assignment need `.?`, `orelse` or a capture first.
- `if (opt)` without a capture doesn't compile. Write `if (opt != null)`.
- `?u8` takes 2 bytes, for the null flag. Optional pointers cost nothing extra: module 06.
- `E!?T` is checked for errors first: `try f()` gives a `?T`. To flatten both to a default, write
  `f() catch null orelse d`.

## Captures

```zig
if (cached) |value| use(value) else reset(); // optional: value is a u32
if (withdraw(b, n)) |rest| use(rest) else |err| log(err); // error union; `else |_|` ignores it
while (nextToken()) |t| sum += t; // stops at null
while (try nextLine()) |line| count(line); // E!?T: propagate errors, stop at null
while (readByte()) |byte| {
    use(byte);
} else |err| { // E!T: the error that ended the loop
    log(err);
}
```

- Captures are immutable copies. Pointer captures `|*x|` come in module 04.
- On an optional `while`, `else { … }` runs when null ends the loop.
- `if (r) |v| { … } else |err| switch (err) { … }` handles success and each error in one place.

## Tests

```zig
try std.testing.expectError(error.InsufficientFunds, withdraw(3, 5));
try std.testing.expectEqual(null, lookup(9)); // works on optionals
try std.testing.expect(!try isEven(3)); // `!` and `try` are both prefix operators
```

## Precedence

Highest first. Operators on the same line group left to right.

```
x()  x[]  x.y  x.?
a!b
!x  -x  -%x  ~x  ?x  try
*  /  %  *%  *|  ||
+  -  +%  -%  +|  -|
<<  >>  <<|
&  ^  |  orelse  catch
==  !=  <  >  <=  >=
and
or
```

- `orelse` and `catch` bind looser than arithmetic and tighter than comparisons: `opt orelse 3 + 1`
  is `opt orelse 4`, and `opt orelse 1 == 1` is `(opt orelse 1) == 1`.
- `try` is a prefix operator, so `try withdraw(b, n) + 1` adds 1 to the unwrapped value.
