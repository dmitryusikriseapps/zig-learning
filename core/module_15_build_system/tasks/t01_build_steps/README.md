# T01: Build Steps

## Description

Write the `build.zig` of a small program: an installed executable, a `run` step that forwards
command-line arguments, and custom top-level steps that depend on other steps.

## Requirements

- Complete `project/build.zig`; the other files of `project/` are finished. Try it from `project/`
  with `zig build --list-steps`, `zig build run -- Ann Bob` and so on.
- `project/src/main.zig` is the `greet` program: without arguments it prints `Hello, world!`, with
  `--help` it prints `usage: greet [name...]`, otherwise it prints `Hello, <name>!` for every
  argument, each on its own line.
- The build declares the standard `-Dtarget` and `-Doptimize` options and builds an executable named
  `greet` from a module whose root source file is `src/main.zig`, for that target and optimize mode.
- The default `install` step installs only `greet`, to `<prefix>/bin/greet`.
- `run`, described as `Run greet`, runs the built `greet` with the arguments given after `--`
  (`zig build run -- Ann Bob`), and installs `greet` first, as `install` does.
- `usage`, described as `Install the usage text`, runs `greet --help`, captures its standard output
  and installs it as `<prefix>/share/greet/usage.txt`. It does not install `greet`.
- `all`, described as `Install greet and the usage text`, depends on `install` and `usage`.
- Only `run` writes to the standard output of `zig build`.
- In Zig 0.17.1, `b.args` no longer exists: a run step forwards the arguments after `--` with
  `addPassthruArgs`.

## Docs

- [Zig Build System](https://ziglang.org/documentation/0.17.1/#Zig-Build-System)
- [std.Build](https://ziglang.org/documentation/0.17.1/std/#std.Build)
- [std.Build.standardTargetOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.standardTargetOptions)
- [std.Build.standardOptimizeOption](https://ziglang.org/documentation/0.17.1/std/#std.Build.standardOptimizeOption)
- [std.Build.createModule](https://ziglang.org/documentation/0.17.1/std/#std.Build.createModule)
- [std.Build.path](https://ziglang.org/documentation/0.17.1/std/#std.Build.path)
- [std.Build.addExecutable](https://ziglang.org/documentation/0.17.1/std/#std.Build.addExecutable)
- [std.Build.installArtifact](https://ziglang.org/documentation/0.17.1/std/#std.Build.installArtifact)
- [std.Build.addRunArtifact](https://ziglang.org/documentation/0.17.1/std/#std.Build.addRunArtifact)
- [std.Build.Step.Run.addPassthruArgs](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Run.addPassthruArgs)
- [std.Build.Step.Run.addArg](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Run.addArg)
- [std.Build.Step.Run.captureStdOut](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Run.captureStdOut)
- [std.Build.addInstallFile](https://ziglang.org/documentation/0.17.1/std/#std.Build.addInstallFile)
- [std.Build.step](https://ziglang.org/documentation/0.17.1/std/#std.Build.step)
- [std.Build.getInstallStep](https://ziglang.org/documentation/0.17.1/std/#std.Build.getInstallStep)
- [std.Build.Step.dependOn](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.dependOn)

## Done When

- `zig build test -Dmodule=15 -Dtask=01` passes.
