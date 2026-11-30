# T10: Roman Numerals

## Description

Read, measure and validate Roman numerals for the values `1...3999`.

## Requirements

- `romanDigitValue(c: u8) u16` returns `1`, `5`, `10`, `50`, `100`, `500`, `1000` for `'I'`, `'V'`, `'X'`, `'L'`, `'C'`, `'D'`, `'M'`, and `0` for every other byte.
- `romanToInt(text: []const u8) u16` returns the value of a canonical Roman numeral. Callers guarantee `text` is canonical.
- `romanLength(value: u16) usize` returns the number of characters of the canonical Roman numeral for `value`. Callers guarantee `1 <= value <= 3999`; any other `value` is `unreachable`.
- `isCanonicalRoman(text: []const u8) bool` returns whether `text` is exactly the canonical Roman numeral of a value in `1...3999`: uppercase only, subtractive forms `IV`, `IX`, `XL`, `XC`, `CD`, `CM` only, and no symbol repeated more than three times in a row.
- The canonical numeral for a value writes thousands, hundreds, tens and ones in that order, each as the shortest valid form.

## Docs

- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [for](https://ziglang.org/documentation/0.17.1/#for)
- [while](https://ziglang.org/documentation/0.17.1/#while)
- [Labeled for](https://ziglang.org/documentation/0.17.1/#Labeled-for)
- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [unreachable](https://ziglang.org/documentation/0.17.1/#unreachable)

## Done When

- `zig build test -Dmodule=02 -Dtask=10` passes.
