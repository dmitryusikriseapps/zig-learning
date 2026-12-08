# Module 01 cheat sheet: Basics

Zig 0.17.1 · [Language reference](https://ziglang.org/documentation/0.17.1/)

## Files and tests

```zig
const std = @import("std"); // a file is a namespace; top-level declarations are order-independent
const solution = @import("solution.zig");

/// Doc comment for the next declaration.
pub fn add(a: u32, b: u32) u32 { // parameters are immutable
    return a + b;
}

test "add" {
    try std.testing.expectEqual(5, add(2, 3)); // (expected, actual), resolved to a common type
}
```

- An unused return value is a compile error. Discard it with `_ = f();`.
- Other helpers: `expect(ok)`, and for floats `expectApproxEqAbs(expected, actual, tolerance)` or
  `expectApproxEqRel`.
- Run: `zig build test -Dmodule=01 -Dtask=03`, or `zig test file.zig`.

## Variables

```zig
const limit: u32 = 100; // prefer const: a var that is never written is a compile error
var total: u64 = 0;
var last: u32 = undefined; // reading it before writing is a bug; Debug fills locals with 0xaa
const answer = 42; // comptime_int; `var x = 5;` doesn't compile, so give a var a type
```

- Unused locals and shadowing any outer name are compile errors.
- Top-level `var`s are global, and their initializers run at compile time. Importers can read and
  write a `pub var`.
- To make a value runtime-known in an experiment: `var x: u8 = 200; _ = &x;`.
- Naming: `snake_case` for values, `camelCase` for functions, `TitleCase` for types.

## Types and literals

| Type                               | Notes                                                    |
| ---------------------------------- | -------------------------------------------------------- |
| `uN`, `iN`                         | any width from 0 to 65535: `u3`, `i48`; two's complement |
| `usize`, `isize`                   | pointer-sized                                            |
| `f16`, `f32`, `f64`, `f80`, `f128` | IEEE-754                                                 |
| `comptime_int`, `comptime_float`   | types of literals; unbounded, compile time only          |
| `bool`, `void`, `type`             | `const Fixed = i32;` makes a type alias                  |

```zig
98_222   0xFF   0o755   0b1111_0000   1e-9   0x1p-2
std.math.maxInt(u48) // 0xFFFF_FFFF_FFFF
std.math.minInt(i7) // -64
@sizeOf(u24) // 4: bytes, including padding
@bitSizeOf(u24) // 24
std.math.inf(f64)   std.math.nan(f64) // these have no literals
```

- A literal must fit its target: `const x: u8 = 256;` doesn't compile, but `const x: u8 = 3.0;`
  does.
- `const f: f32 = 54.0 / 5;` is an ambiguous coercion. Write `54.0 / 5.0`.

## Coercion and casts

- Implicit coercion happens only when no value can be lost:
  - an int or float to a wider type of the same kind: `u8 → i16`, but never `u8 → i8`;
  - an int to a float whose mantissa holds it: `u24 → f32`, `i54 → f64`;
  - a comptime-known value to any type that holds it.
- `@as(T, x)` is coercion with an explicit type, not a cast.
- Cast builtins take their target from the result type (a typed declaration, the return type, or
  `@as(u8, @intCast(x))`). With no result type, they don't compile.
- Binary operands resolve to a common type: `i8 + i16` is `i16`, and `u8 + f32` is `f32`.
  `u32 + i32` and `i32 + f32` don't compile.
- Widen before the operation: `@as(i64, a) * b`. `@as(i64, a * b)` still multiplies in `i32`.

| Builtin                            | Converts                                                 | Value doesn't fit     |
| ---------------------------------- | -------------------------------------------------------- | --------------------- |
| `@intCast`                         | int → int, same value                                    | illegal behavior      |
| `@truncate`                        | int → narrower int, keeps the low bits                   | high bits are dropped |
| `@bitCast`                         | same size, same bits: `u16 ↔ i16`, `f32 ↔ u32`           | n/a                   |
| `@floatFromInt`                    | int → nearest float                                      | n/a                   |
| `@floatCast`                       | float → narrower float                                   | becomes ±infinity     |
| `@round` `@floor` `@ceil` `@trunc` | float → float, or to an int if the result type is an int | illegal behavior      |
| `@intFromFloat`                    | deprecated: same as `@trunc`                             | illegal behavior      |
| `@intFromBool`                     | `bool` → `u1`                                            | n/a                   |

- `u1 + u1` overflows. Widen first: `@as(u2, @intFromBool(a)) + @intFromBool(b)`.

## Arithmetic

| Operators                | On integer overflow             |
| ------------------------ | ------------------------------- |
| `+` `-` `*` `-x`         | illegal behavior                |
| `+%` `-%` `*%` `-%x`     | wraps around                    |
| `+\|` `-\|` `*\|` `<<\|` | clamps to the type's min or max |

```zig
@as(u8, 0) -% 1 // 255
-%@as(i8, -128) // -128
@as(i8, -128) -| 1 // -128
const r = @addWithOverflow(a, b); // r[0]: wrapped result; r[1]: overflow bit (u1)
```

- Illegal behavior: a compile error at compile time, a panic in Debug and ReleaseSafe, undefined
  behavior in ReleaseFast.
- Every operator has a compound form: `+%=`, `+|=`, and so on.
- `@subWithOverflow`, `@mulWithOverflow` and `@shlWithOverflow` work the same way. The overflow bit
  adds as a carry: `high +% other_high +% r[1]`.
- `-x` on an unsigned int doesn't compile. `-%x` does.
- `@min(a, b, …)` and `@max` can return a narrower type: `@min` of a `u32` and a `u8` is a `u8`. To
  clamp, use `std.math.clamp(x, lo, hi)`.

## Integer division

`/` and `%` on runtime signed ints don't compile, even with a literal divisor. Unsigned `/` and `%`
round toward zero.

| Builtin           | Result                                | `-7` and `2` |
| ----------------- | ------------------------------------- | ------------ |
| `@divTrunc(a, b)` | quotient rounded toward zero          | `-3`         |
| `@divFloor(a, b)` | quotient rounded toward −∞            | `-4`         |
| `@divCeil(a, b)`  | quotient rounded toward +∞            | `-3`         |
| `@divExact(a, b)` | quotient; asserts the remainder is 0  | panics       |
| `@rem(a, b)`      | remainder of `@divTrunc`; sign of `a` | `-1`         |
| `@mod(a, b)`      | remainder of `@divFloor`; sign of `b` | `1`          |

- `b == 0` and `minInt / -1` are illegal behavior.
- `%` in C, Java and JS behaves like `@rem`. Python's `%` behaves like `@mod`.
- Use `@divCeil(a, b)` to round up. The classic `(a + b - 1) / b` overflows near `maxInt`.

## Bits

```zig
x | (@as(u32, 1) << i) // set bit i; `1 << i` needs a typed literal when `i` is runtime-known
x & ~(@as(u32, 1) << i) // clear bit i
x ^ (@as(u32, 1) << i) // toggle bit i
x & mask != 0 // test bits: `&` binds tighter than `!=`
@popCount(x) // number of 1 bits
@ctz(x) // index of the lowest 1 bit; 32 when x == 0
32 - @clz(x) // bits needed to represent x
```

- The shift amount's type is the `Log2` of the shifted type's width: `u5` for `u32`, `u6` for `u64`.
  Convert other amounts with `@intCast`.
- `>>` is arithmetic (keeps the sign) on signed types and logical on unsigned types.
- `@popCount`, `@ctz` and `@clz` return the smallest type that holds the bit width: `u6` for `u32`.

## Floats

- Strict IEEE-754: dividing by zero gives ±infinity or NaN. Since `nan != nan`, test with
  `std.math.isNan`. `isInf` and `isFinite` also exist.
- `%` on floats doesn't compile. Use `@rem` or `@mod`. `@round` rounds halfway cases away from zero.
- Literals take the float type: with `c: f32`, `c * 9 / 5 + 32` is entirely `f32`.
- `f32` holds about 7 significant digits and `f64` about 15–16. Every `i32` is exact in `f64` but
  not in `f32`.
- Other math builtins: `@sqrt`, `@sin`, `@exp`, `@log`, `@abs`. `@abs` also works on ints and
  returns an unsigned type: `@abs` of an `i8` is a `u8`.

## Precedence

Highest first. Operators on the same line group left to right.

```
x()  x[]  x.y
!x  -x  -%x  ~x
*  /  %  *%  *|
+  -  +%  -%  +|  -|
<<  >>  <<|
&  ^  |
==  !=  <  >  <=  >=
and
or
```

Unlike C, `&`, `^` and `|` bind tighter than comparisons and share one level: `a | b & c` means
`(a | b) & c`. The logical operators are the keywords `and`, `or` and `!`.
