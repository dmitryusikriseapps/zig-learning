# T10: Release Pipeline

## Description

Write the complete build of a small product: a tested library with a package dependency, a
command-line program with build options, a WebAssembly module with exported functions, and a `dist`
step that builds every release artifact.

## Requirements

- Complete `project/build.zig` and the `.dependencies` of `project/build.zig.zon`; the sources and
  the `project/deps/intmath` package are finished. `dist_targets` lists the release targets.
- `project/build.zig.zon` declares the dependency `intmath` with `.path = "deps/intmath"`; that
  package exposes a module `intmath` and takes the standard `target` and `optimize` options.
- The build declares the standard `-Dtarget` and `-Doptimize` options and:
  - `-Dversion=[string]`, described as `Version reported by calc --version`, defaulting to the
    `.version` of `build.zig.zon` (a `build.zig` can `@import("build.zig.zon")`);
  - `-Dhex=[bool]`, described as `Also print results in hexadecimal`, default `false`.
- `calc` is a public module (root source file `src/calc.zig`) that imports `intmath` from the
  dependency, built for the same target and optimize mode as `calc`.
- The executable `calc` has a root module with root source file `src/main.zig` that imports `calc`
  and a `config` options module declaring `version: []const u8` and `hex: bool`. The default
  `install` step installs it.
- `run`, described as `Run calc`, runs `calc` with the arguments given after `--`.
- `test`, described as `Run calc and cli tests`, runs the tests of the `calc` module and of the
  executable's root module, as test artifacts named `calc` and `cli`.
- `dist`, described as `Build release binaries and the WebAssembly module`, does not install
  `<prefix>/bin/` and:
  - builds `calc` with ReleaseSmall for every triple in `dist_targets`, with all of its modules and
    the dependency built for that target, and installs it to `<prefix>/dist/<triple>/calc`;
  - builds `src/wasm.zig`, which imports `calc`, as an executable named `calc` for
    `wasm32-freestanding` with ReleaseSmall, without an entry point (`entry = .disabled`) and with
    its `export` functions exported from the module (`rdynamic`), and installs it to
    `<prefix>/web/calc.wasm`. Its only function exports are `calc_input` and `calc_eval`.
- A module created with a `target` is compiled for that target only: create a separate `calc` module
  (and dependency instance) for each target, for example in a helper function that takes the target
  and optimize mode.

## Docs

- [WebAssembly](https://ziglang.org/documentation/0.17.1/#WebAssembly)
- [Freestanding](https://ziglang.org/documentation/0.17.1/#Freestanding)
- [@import](https://ziglang.org/documentation/0.17.1/#import)
- [std.Build.Step.Compile](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Compile)
- [std.Build.Step.Compile.Entry](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Compile.Entry)
- [std.Build.dependency](https://ziglang.org/documentation/0.17.1/std/#std.Build.dependency)
- [std.Build.addModule](https://ziglang.org/documentation/0.17.1/std/#std.Build.addModule)
- [std.Build.resolveTargetQuery](https://ziglang.org/documentation/0.17.1/std/#std.Build.resolveTargetQuery)
- [std.Build.addInstallArtifact](https://ziglang.org/documentation/0.17.1/std/#std.Build.addInstallArtifact)
- [std.Build.Step.Options.addOption](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Options.addOption)
- [std.Build.addTest](https://ziglang.org/documentation/0.17.1/std/#std.Build.addTest)

## Done When

- `zig build test -Dmodule=15 -Dtask=10` passes.
