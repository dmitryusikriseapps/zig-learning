# T02: Modules

## Description

Split a project into modules: a private helper module, a public library module that imports it, an
executable that imports the library, and a `test` step that runs the tests of every module.

## Requirements

- Complete `project/build.zig`; the sources in `project/src/` are finished and contain `test`
  blocks.
- The build declares the standard `-Dtarget` and `-Doptimize` options; every module below uses that
  target and optimize mode.
- `charset` is a private module (`b.createModule`) with root source file `src/charset.zig`.
- `textkit` is a public module named `textkit` (`b.addModule`), so packages that depend on this one
  can import it. Its root source file is `src/textkit.zig`, and it imports `charset` under the name
  `charset`.
- The executable `wordstat` has a root module with root source file `src/main.zig` that imports
  `textkit` under the name `textkit` (it does not need `charset`: imports are not transitive). The
  default `install` step installs it to `<prefix>/bin/wordstat`.
- `test`, described as `Run unit tests`, compiles and runs the tests of `charset`, `textkit` and the
  executable's root module, as three test artifacts named `charset`, `textkit` and `wordstat` (the
  names appear in `zig build test --summary all`).

## Docs

- [@import](https://ziglang.org/documentation/0.17.1/#import)
- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [Compilation Model](https://ziglang.org/documentation/0.17.1/#Compilation-Model)
- [std.Build.createModule](https://ziglang.org/documentation/0.17.1/std/#std.Build.createModule)
- [std.Build.addModule](https://ziglang.org/documentation/0.17.1/std/#std.Build.addModule)
- [std.Build.Module.CreateOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.CreateOptions)
- [std.Build.Module.Import](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.Import)
- [std.Build.Module.addImport](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addImport)
- [std.Build.addTest](https://ziglang.org/documentation/0.17.1/std/#std.Build.addTest)
- [std.Build.TestOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.TestOptions)
- [std.Build.addRunArtifact](https://ziglang.org/documentation/0.17.1/std/#std.Build.addRunArtifact)

## Done When

- `zig build test -Dmodule=15 -Dtask=02` passes.
