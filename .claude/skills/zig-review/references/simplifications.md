# Shortcut checklist

Shortcuts that come from using a language feature better. Each item only applies when the shorter
form is in scope for the task (see `scope.md`), and the task doesn't ask to practice the longer
form. Module and task numbers are where the shorter form is introduced.

None of these is a license to change the algorithm: the loop, the order of steps and the split into
functions stay as the user wrote them (see "What the review is for" in `SKILL.md`).

## Typing and casts

- **Redundant type annotation on `const`**: `const byte: u8 = text[i];` → `const byte = text[i];`
  when the right-hand side already has that type. Keep it when it changes the type: a literal that
  would otherwise be `comptime_int`/`comptime_float`, or a deliberate widening
  (`const total: u64 = a;`).
- **`var` needs its type, `const` usually doesn't**: `var i: usize = 0;` is required (a `var` can't
  be `comptime_int`), so don't flag that.
- **Redundant `@as`**: when the result type is already known (a return value, a typed parameter, an
  assignment to a typed variable, a `switch`/`if` result with a known type), `@as(T, x)` is noise.
  It's needed to pick the type of a literal or to widen one operand before arithmetic
  (`@as(u64, a) * b`).
- **Unneeded cast builtins**: widening (`u8` → `u32`, `u32` → `u64`, `i8` → `i16`, `u8` → `i16`) and
  integer → float when the value fits are implicit coercions, so `@intCast` or `@floatFromInt` there
  isn't needed. `@intCast` where the value is provably in range of the narrower type is still
  needed: flag only true widenings.
- **Repeated widening**: the same `@as(u64, a)` written several times → widen once into a local.
- **`@intCast(x)` inside `@as(T, @intCast(x))`** when `T` is already the result type → drop `@as`.

## Expressions and conditions

- `if (c) return true; return false;` / `if (c) true else false` → `return c;`, `c`.
- `x == true` → `x`; `x == false` → `!x`.
- `if (c) { return a; } return b;` → `return if (c) a else b;` (02/t01) when both are short.
- `x = x + 1` → `x += 1` (also `-=`, `*=`, `<<=`, `+%=`, `+|=` …).
- Redundant parentheses: `if ((a + b <= c) or (b + c <= a))` → `if (a + b <= c or b + c <= a)`.
  Comparison binds tighter than `and`/`or`; `zig fmt` doesn't remove them. Keep parentheses that are
  required (chained comparisons like `a < b < c` don't compile) or that clarify `and`/`or` mixes.
- A hand-written overflow check → wrapping `+%` (01/t05), saturating `+|` (01/t06) or
  `@addWithOverflow` (01/t07), whichever matches the intent.
- A literal for a type bound → `std.math.maxInt(T)` / `std.math.minInt(T)`.
- `if`/`else if` chains comparing one value against constants or ranges → `switch` (02/t02).

## Switch

- Prongs with identical bodies → one prong with a list `'a', 'e' =>` or a range `'0'...'9'`.
- `else => unreachable` vs. listing the remaining values: on an integer type, prefer the prongs that
  state the real domain and keep `else => unreachable` only for values the caller guarantees can't
  occur (02/t09).

## Loops

- `var i: usize = 0; while (i < n) : (i += 1)` → `for (0..n) |i|` (02/t04).
- Index loop over a slice used only to read `s[i]` → `for (s) |x|`; with the index →
  `for (s, 0..) |x, i|` (02/t05). Several slices of the same length → `for (a, b) |x, y|`.
- `while (true) { if (!cond) break; … }` → `while (cond) { … }`.
- A `while` that updates its counter on every path → move the update into the continue expression
  `: (i += 1)` (02/t03).
- `break :label` / `continue :label` targeting the innermost loop → drop the label. A label that's
  still used by another `break` stays.

## Blocks and functions

- A labeled block that only wraps one expression (`blk: { break :blk x; }`) → `x`.
- A labeled block that only combines conditions with `break :blk true/false` → one boolean
  expression (unless the task practices labeled blocks).
- Variables declared far from their first use, or wider in scope than needed → move closer.
- Dead code: unreachable branches, computed-but-unused values, leftover debug code.

## Errors and optionals (module 03)

- An error union compared with `==` (`if (res == error.X)`), followed by `res catch unreachable` →
  `catch |err|` with an `if` or `switch` on `err` (03/t04, `switch` on errors 03/t07).
- A flag or optional variable filled in a `catch` block and returned later → `x catch |e| return e;`
  or `catch null`, `orelse` (03/t02, 03/t04).
- `try f() == false` → `!try f()`.
- `return if (c) return a else …` → plain `if (c) return a;` statements: `return` inside a `return`
  expression.
- An explicit error set declared only to spell `Set.Name` in functions whose error sets are inferred
  → `error.Name` (03/t06).
- `errdefer` after the last `try` of a function: it can never run.
- `if (i < s.len) … s[i]` where a function returning `?T` already does that check → `if (f()) |v|`
  (03/t09), when the README asks for captures.

## Things the compiler already catches

Don't spend findings on these, they don't compile: unused locals and parameters, pointless `_ = x;`
discards, a `var` that's never mutated, shadowing, unused labels, an `else => unreachable` prong
when every value is already handled, `///` above a statement.
