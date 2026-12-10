# T04: Conditional Compilation

## Description

Read the compilation target and build settings from `@import("builtin")`, branch on them at compile
time, and query other targets through `std.Target`.

## Requirements

- `@import("builtin").target` is the `std.Target` of the compilation; the older `builtin.os`,
  `builtin.cpu` and `builtin.mode` are deprecated in favor of `builtin.target.os`,
  `builtin.target.cpu` and `builtin.optimize`.
- `Platform` is `enum { linux, darwin, windows, wasm, other }`.
- `platformOf(target: *const std.Target) Platform` returns `.wasm` for every WebAssembly
  architecture, whatever the OS; otherwise `.linux` for Linux, `.darwin` for every Darwin OS (macOS,
  iOS and the others), `.windows` for Windows and `.other` for the rest.
- `nativePlatform() Platform` returns `platformOf` of the compilation target, evaluated at compile
  time.
- `exeName(buffer: []u8, target: *const std.Target, name: []const u8) error{NoSpaceLeft}![]u8`
  writes `name` followed by the executable extension of `target` (`.exe` on Windows, `.wasm` for
  WebAssembly, none on Linux and macOS) to `buffer` and returns the written part.
- `dynamicLibName(buffer: []u8, target: *const std.Target, name: []const u8) error{NoSpaceLeft}![]u8`
  writes the file name of a dynamic library called `name` on `target`: the target's library prefix,
  `name`, and its dynamic library suffix (`libzap.so`, `libzap.dylib`, `zap.dll`).
- `describe(buffer: []u8, target: *const std.Target) error{NoSpaceLeft}![]u8` writes
  `<arch>-<os> <bits>-bit <endian>-endian`, for example `x86_64-linux 64-bit little-endian`: the tag
  names of the CPU architecture and OS, the pointer width in bits, and the byte order of the
  architecture (`little` or `big`).
- The three writers return `error.NoSpaceLeft` when `buffer` is too small.
- `BuildInfo` holds `optimize: std.lang.Optimize`, `safety_checks: bool`, `is_test: bool`,
  `single_threaded: bool` and `link_libc: bool`.
- `buildInfo() BuildInfo` returns the optimize mode of the compilation, whether that mode has
  runtime safety checks (Debug and ReleaseSafe), and the `is_test`, `single_threaded` and
  `link_libc` values of `builtin`.
- `pageSize() usize` returns `16384` on aarch64 Darwin targets and `4096` on other aarch64 and
  x86_64 targets. On every other architecture, calling it is a compile error
  `unsupported architecture` (`@compileError`): branches on compile-time known values are only
  analyzed when they are taken, so the function still compiles for supported targets.

## Docs

- [Compile Variables](https://ziglang.org/documentation/0.17.1/#Compile-Variables)
- [Detecting Test Build](https://ziglang.org/documentation/0.17.1/#Detecting-Test-Build)
- [Single Threaded Builds](https://ziglang.org/documentation/0.17.1/#Single-Threaded-Builds)
- [Optimization Mode](https://ziglang.org/documentation/0.17.1/#Optimization-Mode)
- [Targets](https://ziglang.org/documentation/0.17.1/#Targets)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)
- [@compileError](https://ziglang.org/documentation/0.17.1/#compileError)
- [std.Target](https://ziglang.org/documentation/0.17.1/std/#std.Target)
- [std.Target.exeFileExt](https://ziglang.org/documentation/0.17.1/std/#std.Target.exeFileExt)
- [std.Target.libPrefix](https://ziglang.org/documentation/0.17.1/std/#std.Target.libPrefix)
- [std.Target.dynamicLibSuffix](https://ziglang.org/documentation/0.17.1/std/#std.Target.dynamicLibSuffix)
- [std.Target.ptrBitWidth](https://ziglang.org/documentation/0.17.1/std/#std.Target.ptrBitWidth)
- [std.Target.Cpu.Arch.endian](https://ziglang.org/documentation/0.17.1/std/#std.Target.Cpu.Arch.endian)
- [std.Target.Cpu.Arch.isWasm](https://ziglang.org/documentation/0.17.1/std/#std.Target.Cpu.Arch.isWasm)
- [std.Target.Os.Tag.isDarwin](https://ziglang.org/documentation/0.17.1/std/#std.Target.Os.Tag.isDarwin)
- [std.lang.Optimize](https://ziglang.org/documentation/0.17.1/std/#std.lang.Optimize)
- [std.fmt.bufPrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.bufPrint)

## Done When

- `zig build test -Dmodule=15 -Dtask=04` passes.
