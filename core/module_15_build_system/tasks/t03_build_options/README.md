# T03: Build Options

## Description

Declare typed `-D` options in `build.zig` and pass their values to the program as a generated
`config` module.

## Requirements

- Complete `project/build.zig`; `project/src/main.zig` is the finished `banner` program. It prints
  `<greeting>, <name>!` (`name` is the first argument, `world` without one), in upper case when
  `shout` is set, `repeat` times, in one of three styles: `plain` (the line), `box` (the line framed
  by `+---+` borders and `| ... |`) or `underline` (the line, then a line of `=`).
- The build declares the standard `-Dtarget` and `-Doptimize` options and these project options,
  listed by `zig build --help` with these types and descriptions:
  - `-Dgreeting=[string]`, `Greeting word`, default `Hello`;
  - `-Drepeat=[int]`, `How many times to print the banner (1-9)`, a `u8`, default `1`;
  - `-Dshout=[bool]`, `Print the banner in upper case`, default `false`;
  - `-Dstyle=[enum]`, `Banner style`, with the values `plain`, `box` and `underline` in this order,
    default `plain`.
- The executable `banner` (root source file `src/main.zig`, installed by `install`) imports a module
  named `config` created with `b.addOptions`. It declares `greeting: []const u8`, `repeat: u8`,
  `shout: bool` and `style`, an enum with the tags `plain`, `box` and `underline`.
- `run`, described as `Run banner`, runs `banner` with the arguments given after `--`.
- A `-Drepeat` value outside `1` to `9` fails every step that builds `banner` with the message
  `-Drepeat must be between 1 and 9` (use a `Fail` step that the compile step depends on, so
  `zig build --help` still works).
- Values that do not fit the option type, such as `-Drepeat=300` or `-Dstyle=fancy`, are rejected by
  `b.option` itself.

## Docs

- [Zig Build System](https://ziglang.org/documentation/0.17.1/#Zig-Build-System)
- [std.Build.option](https://ziglang.org/documentation/0.17.1/std/#std.Build.option)
- [std.Build.addOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.addOptions)
- [std.Build.Step.Options](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Options)
- [std.Build.Step.Options.addOption](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Options.addOption)
- [std.Build.Module.addOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addOptions)
- [std.Build.addFail](https://ziglang.org/documentation/0.17.1/std/#std.Build.addFail)
- [std.Build.Step.Fail](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Fail)
- [std.Build.Step.dependOn](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.dependOn)

## Done When

- `zig build test -Dmodule=15 -Dtask=03` passes.
