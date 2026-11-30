# T02: Switch Ranges

## Description

Classify numbers and characters with `switch` prongs that match ranges and lists of values.

## Requirements

- `letterGrade(score: u7) u8` returns `'A'` for `90...100`, `'B'` for `80...89`, `'C'` for `70...79`, `'D'` for `60...69`, `'F'` for `0...59` and `'?'` for scores above `100`.
- `charClass(c: u8) u8` returns `'d'` for ASCII digits, `'l'` for lowercase ASCII letters, `'u'` for uppercase ASCII letters, `'s'` for `' '`, `'\t'`, `'\n'` and `'\r'`, and `'o'` for every other byte.
- `daysInMonth(month: u4, leap: bool) u5` returns the number of days in month `1...12`, with February having `29` days when `leap` is `true`; it returns `0` for `0` and `13...15`.
- `isVowel(c: u8) bool` returns whether `c` is one of `a`, `e`, `i`, `o`, `u` in either case.

## Docs

- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [Exhaustive Switching](https://ziglang.org/documentation/0.17.1/#Exhaustive-Switching)
- [String Literals and Unicode Code Point Literals](https://ziglang.org/documentation/0.17.1/#String-Literals-and-Unicode-Code-Point-Literals)

## Done When

- `zig build test -Dmodule=02 -Dtask=02` passes.
