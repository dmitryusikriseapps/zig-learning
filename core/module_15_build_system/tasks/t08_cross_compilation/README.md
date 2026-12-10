# T08: Cross Compilation

## Description

Build one program for several operating systems and CPU architectures from a single machine, and
collect the binaries of a release in per-target folders.

## Requirements

- Complete `project/build.zig`; `project/src/main.zig` prints `hello from <arch>-<os>` for the
  target it was compiled for. `release_targets` lists the release targets as `<arch>-<os>-<abi>` or
  `<arch>-<os>` triples.
- The build declares the standard `-Dtarget` and `-Doptimize` options and installs an executable
  named `hello` (root source file `src/main.zig`) for them to `<prefix>/bin/`, so
  `zig build -Dtarget=x86_64-linux-musl` produces a Linux binary on any host.
- `release`, described as `Build small binaries for every release target`, builds `hello` with
  ReleaseSmall for each of `release_targets`, whatever `-Doptimize` says, and installs it to
  `<prefix>/release/<triple>/hello` (`hello.exe` on Windows), using the triple exactly as written in
  `release_targets`. It does not install `<prefix>/bin/`.
- Targets come from a `std.Target.Query` (parsed from the triple) resolved with
  `b.resolveTargetQuery`; the install folder is chosen with `b.addInstallArtifact` and a custom
  `dest_dir`.
- The binaries are not run, since they are built for other machines. The tests read their headers
  instead: the ELF magic `\x7fELF` and machine (`62` for x86_64, `183` for aarch64), the Mach-O
  magic `0xfeedfacf` and CPU type (`0x0100000c` for arm64), and the PE `MZ` and `PE\0\0` signatures
  with machine `0x8664`. ReleaseSmall binaries carry no DWARF debug info, while the Debug ones do.

## Docs

- [Targets](https://ziglang.org/documentation/0.17.1/#Targets)
- [Optimization Mode](https://ziglang.org/documentation/0.17.1/#Optimization-Mode)
- [std.Target.Query](https://ziglang.org/documentation/0.17.1/std/#std.Target.Query)
- [std.Target.Query.parse](https://ziglang.org/documentation/0.17.1/std/#std.Target.Query.parse)
- [std.Build.resolveTargetQuery](https://ziglang.org/documentation/0.17.1/std/#std.Build.resolveTargetQuery)
- [std.Build.ResolvedTarget](https://ziglang.org/documentation/0.17.1/std/#std.Build.ResolvedTarget)
- [std.Build.addInstallArtifact](https://ziglang.org/documentation/0.17.1/std/#std.Build.addInstallArtifact)
- [std.Build.Step.InstallArtifact.Options](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.InstallArtifact.Options)
- [std.Build.InstallDir](https://ziglang.org/documentation/0.17.1/std/#std.Build.InstallDir)
- [std.Build.fmt](https://ziglang.org/documentation/0.17.1/std/#std.Build.fmt)

## Done When

- `zig build test -Dmodule=15 -Dtask=08` passes.
