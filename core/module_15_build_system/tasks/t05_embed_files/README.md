# T05: Embed Files

## Description

Embed a text file and a binary file into the program with `@embedFile` and turn them into lookup
tables at compile time.

## Requirements

- `data/words.txt` holds one word per line, sorted in byte order, each line ending with `\n`.
  `data/palette.bin` is a binary file: the 4 bytes `PAL1`, a count byte `n`, then `n` colors of 3
  bytes each (red, green, blue).
- `@embedFile` paths are relative to the source file, like `@import`, and must stay inside the
  module's root directory (here the task folder). The result is a pointer to a zero-terminated
  array, `*const [N:0]u8`.
- `wordsText() [:0]const u8` returns the embedded contents of `data/words.txt`.
- `wordList() []const []const u8` returns the words of `data/words.txt` in file order, from a table
  built at compile time (raise the limit with `@setEvalBranchQuota` where needed).
- `isWord(word: []const u8) bool` returns whether `word` equals one of the listed words. Searching
  the sorted table with a binary search is enough.
- `wordsChecksum() u32` returns the CRC-32 of `data/words.txt` (`std.hash.Crc32`), computed at
  compile time.
- `Color` is `struct { r: u8, g: u8, b: u8 }`.
- `palette() []const Color` returns the colors of `data/palette.bin` in file order, from a table
  parsed at compile time. A file that does not start with `PAL1`, or whose length is not
  `5 + 3 * n`, is a compile error.
- `colorIndex(color: Color) ?usize` returns the index of the first palette color equal to `color`,
  or `null`.

## Docs

- [@embedFile](https://ziglang.org/documentation/0.17.1/#embedFile)
- [Sentinel-Terminated Pointers](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Pointers)
- [Sentinel-Terminated Slices](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Slices)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)
- [@setEvalBranchQuota](https://ziglang.org/documentation/0.17.1/#setEvalBranchQuota)
- [@compileError](https://ziglang.org/documentation/0.17.1/#compileError)
- [std.mem.tokenizeScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.tokenizeScalar)
- [std.mem.order](https://ziglang.org/documentation/0.17.1/std/#std.mem.order)
- [std.hash.Crc32](https://ziglang.org/documentation/0.17.1/std/#std.hash.Crc32)

## Done When

- `zig build test -Dmodule=15 -Dtask=05` passes.
