# T10: Check Runner

## Description

Build `zcheck`, a command-line program with subcommands and struct-defined flags that lists or runs shell checks from a file and reports colored results, a summary and log messages.

## Requirements

- `ColorChoice = enum { auto, always, never }` and `Flags = struct { fail_fast: bool = false, quiet: bool = false, verbose: bool = false, color: ColorChoice = .auto }`.
- `RunError = std.Io.Terminal.SetColorError || std.mem.Allocator.Error`.
- `run(gpa: std.mem.Allocator, io: std.Io, dir: std.Io.Dir, args: []const []const u8, stdout: std.Io.Terminal, stderr: *std.Io.Writer) RunError!u8` runs the program and returns its exit code; `args` excludes the program name and paths are relative to `dir`.
- Arguments are `<command> [flags] <file>`; after the command, flags and the file may come in any order:
  - The commands are `list` and `run`.
  - The flags are the fields of `Flags` with the rules of T03: `--fail-fast`, `--quiet`, `--verbose` and their `--no-` forms, and `--color=<value>` or `--color <value>` with a `ColorChoice` tag name.
  - Every argument that does not start with `--` is the file; exactly one is required.
- A usage error writes `zcheck: <message>\n` followed by `usage: zcheck <list|run> [--fail-fast] [--quiet] [--verbose] [--color <auto|always|never>] <file>\n` to `stderr` and returns `2`. Arguments are checked in order and the first error decides; the messages are:
  - `missing command` without arguments, `unknown command '<arg>'` for any other command.
  - `unknown flag '<arg>'`, `missing value for '<arg>'` and `invalid value for '<arg>'`, with the whole argument, including a value given with `=` to a `bool` flag.
  - `unexpected argument '<arg>'` for a second file, and `missing file` after the last argument when no file was given.
- The file holds one check per line. Lines are trimmed of spaces, tabs and `\r`; empty lines and lines starting with `#` are skipped. A file that cannot be read, or is larger than 1 MiB, writes `zcheck: <file>: <error name>\n` to `stderr` and returns `2`; `error.OutOfMemory` is returned instead.
- `list` writes `<n>. <check>\n` for each check, numbered from 1, and returns `0`.
- `run` runs each check in order as `/bin/sh -c <check>` with `dir` as the working directory; its output is captured and discarded:
  - With `--verbose`, `info(zcheck): running '<check>'\n` is written to `stderr` before each check.
  - A check passes when it exits with code `0`; it writes the line `[PASS] <check>` in the style of T01, unless `--quiet` is set.
  - A failing check always writes `[FAIL] <check> (<termination>)` in the style of T01, where the termination is formatted with `std.process.Child.Term.format`, or is the error name when the check cannot be started. With `--verbose`, the first line of its standard error, when not empty, is then written to `stderr` as `warning(zcheck): <line>\n`.
  - With `--fail-fast`, no further checks run after the first failure.
  - Finally `<passed> passed, <failed> failed` is written in `green` when nothing failed and in `red` otherwise, followed by `reset` and `\n`, counting only checks that ran.
  - Returns `0` when no check failed and `1` otherwise.
- Colors follow `--color`: `always` uses `.escape_codes`, `never` uses `.no_color` and `auto` keeps the mode of `stdout`.
- `stdout` and `stderr` are flushed before `run` returns; a failing writer returns `error.WriteFailed`.
- `main(init: std.process.Init) !u8` calls `run` with the process arguments after the program name, the current working directory opened as `"."` (`std.Io.Dir.cwd()` itself cannot be the working directory of a child), a buffered standard output whose mode is detected with `NO_COLOR` and `CLICOLOR_FORCE` from the environment, and a buffered standard error, and returns its exit code.

## Docs

- [Entry Point](https://ziglang.org/documentation/0.17.1/#Entry-Point)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [Labeled while](https://ziglang.org/documentation/0.17.1/#Labeled-while)
- [std.Io.Terminal](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal)
- [std.Io.Terminal.Mode.detect](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.Mode.detect)
- [std.Io.Dir.readFileAlloc](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.readFileAlloc)
- [std.Io.Dir.openDir](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.openDir)
- [std.process.run](https://ziglang.org/documentation/0.17.1/std/#std.process.run)
- [std.process.Child.Term](https://ziglang.org/documentation/0.17.1/std/#std.process.Child.Term)
- [std.process.Init](https://ziglang.org/documentation/0.17.1/std/#std.process.Init)
- [std.mem.splitScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.splitScalar)
- [std.mem.trim](https://ziglang.org/documentation/0.17.1/std/#std.mem.trim)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)

## Done When

- `zig build test -Dmodule=11 -Dtask=10` passes.
