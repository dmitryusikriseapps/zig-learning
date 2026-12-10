# T09: Generated Code

## Description

Generate Zig source at build time with a helper program, write small generated files from
`build.zig`, and compile a C source file into the same executable.

## Requirements

- Complete `project/build.zig`; everything else in `project/` is finished.
- `tools/gen_units.zig` is a generator: `gen_units <input.txt> <output.zig>` reads
  `<name> <meters per unit>` lines and writes a Zig file that declares
  `pub const Unit = enum { ... }` and `pub const meters = [_]f64{ ... }`.
- `src/main.zig` is the `convert` program. It imports a module `units` (the generated file), a
  module `build_info` that declares `name` and `optimize` strings, and calls the C function
  `checksum` through its own `extern` declaration. `convert <value> <from> <to>` converts between
  units, `convert --info` prints `<name> (<optimize>), <count> units`, `convert --checksum <text>`
  prints the checksum of `text`.
- The build declares the standard `-Dtarget` and `-Doptimize` options.
- The generator is an executable built for the machine that runs the build (`b.graph.host`), not for
  `-Dtarget`, so cross-compiling still works. A run step runs it with `data/units.txt` as an input
  file argument and an output file argument named `units.zig`. The output `LazyPath` is the root
  source file of the `units` module.
- `build_info` is a module whose root source file `build_info.zig` is written by a `WriteFile` step
  (`b.addWriteFiles`) with the content `pub const name = "convert";` and
  `pub const optimize = "<mode>";` on two lines, where `<mode>` is the tag name of the optimize mode
  (`debug`, `safe`, `fast` or `small`).
- `convert`'s root module (root source file `src/main.zig`) imports `units` and `build_info` under
  those names, links libc, has `c/include` as an include path, and compiles `c/checksum.c` with the
  flags `-std=c99` and `-DCHECKSUM_SEED=7`. The default `install` step installs `convert`.
- `run`, described as `Run convert`, runs `convert` with the arguments given after `--`.
- Run steps with input and output files are cached: the generator runs again only when it or
  `data/units.txt` changes.

## Docs

- [C](https://ziglang.org/documentation/0.17.1/#C)
- [Mixing Object Files](https://ziglang.org/documentation/0.17.1/#Mixing-Object-Files)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [std.Build.Graph](https://ziglang.org/documentation/0.17.1/std/#std.Build.Graph)
- [std.Build.Step.Run.addFileArg2](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Run.addFileArg2)
- [std.Build.Step.Run.addOutputFileArg2](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Run.addOutputFileArg2)
- [std.Build.LazyPath](https://ziglang.org/documentation/0.17.1/std/#std.Build.LazyPath)
- [std.Build.addWriteFiles](https://ziglang.org/documentation/0.17.1/std/#std.Build.addWriteFiles)
- [std.Build.Step.WriteFile.add](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.WriteFile.add)
- [std.Build.Module.addCSourceFile](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addCSourceFile)
- [std.Build.Module.CSourceFile](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.CSourceFile)
- [std.Build.Module.addIncludePath](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addIncludePath)
- [std.Build.Module.CreateOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.CreateOptions)

## Done When

- `zig build test -Dmodule=15 -Dtask=09` passes.
