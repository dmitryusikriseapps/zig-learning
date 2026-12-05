# Scope check

Modules are sequential, and so are the tasks inside a module. For task `KK` of module `NN`, the
allowed features are:

- everything from modules `01`..`NN-1`: their topics in the module table of `README.md`, their
  `docs.md` and their tasks' `README.md` files;
- from module `NN`: tasks `t01`..`tKK` (folder names and `README.md`, including the **Docs** links)
  and the module's `docs.md`;
- anything that appears in the task's own stub and tests (base version): types in signatures (e.g.
  `[]const u8` in module 02), and `std.testing` usage.

Everything else is out of scope. Before flagging a feature, confirm where it's introduced:

```sh
grep -rlF -- '<feature>' core/*/docs.md core/*/tasks/*/README.md | sort
```

The first hit by module and task is where it's introduced. Use it to say which module or task it
belongs to ("`orelse`: module 03, t02").

## Tiny exceptions

Report these as **nit** ("not covered yet, but fine"), not as **must**:

- Builtins and `std.math` helpers that add no new concept and appear in the language reference
  sections already linked: e.g. `@min`/`@max` before 01/t10, `std.math.maxInt` outside 01/t01.
- Reading `.len` and indexing `s[i]` of a slice that the stub already passes in.

A feature that introduces a **new concept** is never an exception: `comptime`, error unions,
optionals, structs/enums/unions, pointers, slicing `s[a..b]`, `std.mem`, allocators, and so on.

## Landmarks: where commonly leaked features are introduced

Taken from the task READMEs and `docs.md` files; entries without a task number follow the module
topics. When in doubt, grep as shown above.

| Feature                                                                               | Introduced |
| ------------------------------------------------------------------------------------- | ---------- |
| `@divTrunc`, `@divFloor`, `@mod`, `@rem`                                              | 01/t04     |
| `+%`, `-%`, `*%`                                                                      | 01/t05     |
| `+\|`, `-\|`, `*\|`, `<<\|`                                                           | 01/t06     |
| `@addWithOverflow`, `@shlWithOverflow`, …                                             | 01/t07     |
| `@intCast`, `@truncate`, `@floatFromInt`, `@intFromFloat`, `@bitCast`, `@intFromBool` | 01/t09     |
| `@min`, `@max`                                                                        | 01/t10     |
| `if` expressions, `if` without captures                                               | 02/t01     |
| `switch` ranges `a...b` and lists `a, b =>`                                           | 02/t02     |
| `while` with continue expression `: (i += 1)`                                         | 02/t03     |
| `for` over ranges `0..n`                                                              | 02/t04     |
| `for` over several sequences `for (a, b, 0..)`                                        | 02/t05     |
| labeled `while`/`for`, `break :label`, `continue :label`                              | 02/t06     |
| labeled blocks `blk: {}`, labeled `switch` with `continue :sw`                        | 02/t07     |
| `defer`                                                                               | 02/t08     |
| `unreachable`, `noreturn`                                                             | 02/t09     |
| error sets, `!T`                                                                      | 03/t01     |
| optionals `?T`, `null`, `orelse`, `.?`                                                | 03/t02     |
| `try`                                                                                 | 03/t03     |
| `catch`                                                                               | 03/t04     |
| `errdefer`                                                                            | 03/t08     |
| optional and error-union captures `if (x) \|v\|`, `while (it.next()) \|v\|`           | 03/t09     |
| structs, methods, default field values, `@This`                                       | 04/t01–t03 |
| tuples, destructuring `const a, const b = …`                                          | 04/t04     |
| enums, `@intFromEnum`, `@enumFromInt`                                                 | 04/t05     |
| tagged unions, `union(enum)`                                                          | 04/t07     |
| pointer captures `\|*x\|`                                                             | 04         |
| packed structs                                                                        | 04/t09     |
| arrays `[N]T` literals, `++`, `**`, `@splat`                                          | 05         |
| slicing `s[a..b]`, `s[a..][0..n]`, sentinels `[:0]`                                   | 05/t03–t04 |
| `std.mem.*`, `@memcpy`, `@memset`                                                     | 05         |
| `std.ascii.*`                                                                         | 05/t06     |
| `std.unicode.*`                                                                       | 05/t07     |
| multiline string literals `\\`                                                        | 05/t09     |
| pointers `*T`, `&x`, `[*]T`, `?*T`, `@ptrCast`, `@alignCast`                          | 06         |
| allocators, `ArrayList`, hash maps                                                    | 07         |
| `comptime`, functions returning `type`, generic structs                               | 08         |
| `anytype`, `@TypeOf`                                                                  | 08/t05     |
| `inline for`, `inline while`                                                          | 08/t06     |
| `inline` switch prongs                                                                | 08/t07     |
| `@compileError`, `std.fmt`                                                            | 08/t08     |
| `@typeInfo`, `@field`, `@hasDecl`, `@hasField`, `std.meta`, `@tagName`                | 09         |
| `std.Io`, `std.debug.print`, `std.fmt.parseInt`, files, JSON                          | 10         |
| `extern`, `export`, `callconv`, `[*c]T`, `c_int`, `opaque`                            | 12         |
| threads, atomics, `threadlocal`                                                       | 13         |
| `std.debug.assert`, `@branchHint`, `@Vector`, `@reduce`, `@select`, `@shuffle`        | 14         |

## Suggested fixes

Every fix you suggest must pass this same check. If a later feature would clearly fit better,
mention it at most as a side note ("`std.mem.indexOfScalar` would do this, module 05"), without
relying on it.
