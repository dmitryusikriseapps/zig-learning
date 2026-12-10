# zig-learning

Exercises for learning [Zig](https://ziglang.org/).

## Requirements

- Zig `0.17.1`
- ZLS `0.17.0` (optional, for editor support)

## Modules

| NN  | Module                                                                          | Topics                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| --- | ------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 01  | [basics](core/module_01_basics/docs.md)                                         | primitive and arbitrary-width integers, variables, operators, wrapping and saturating arithmetic, overflow builtins, floats, casts                                                                                                                                                                                                                                                                                                                                                      |
| 02  | [control_flow](core/module_02_control_flow/docs.md)                             | if/else expressions, switch ranges and lists, while with continue expressions, for over ranges and multiple sequences, labeled loops, blocks and switch, defer, unreachable, noreturn                                                                                                                                                                                                                                                                                                   |
| 03  | [functions_errors_optionals](core/module_03_functions_errors_optionals/docs.md) | functions, pass-by-value parameters, error sets and error unions, try, catch, errdefer, merged and inferred error sets, switching on errors, optionals, orelse, .?, optional and error-union captures                                                                                                                                                                                                                                                                                   |
| 04  | [structs_enums_unions](core/module_04_structs_enums_unions/docs.md)             | structs with methods and default fields, file structs, tuples and destructuring, enums, non-exhaustive enums, tagged unions, pointer captures, packed structs                                                                                                                                                                                                                                                                                                                           |
| 05  | [arrays_slices_strings](core/module_05_arrays_slices_strings/docs.md)           | fixed and multidimensional arrays, ++ and @splat, slices and slicing by length, sentinel-terminated arrays/slices/pointers, std.mem search/split/tokenize, std.ascii, UTF-8 and std.unicode, caller-provided buffers, multiline literals and escapes                                                                                                                                                                                                                                    |
| 06  | [pointers_memory](core/module_06_pointers_memory/docs.md)                       | single-item, many-item and optional pointers, array/slice/pointer coercion, alignment, pointer casts and byte views, lifetime and ownership, linked nodes, illegal behavior and build modes, overlapping copies with @memmove, @constCast, @ptrFromInt and tagged addresses, volatile and allowzero pointers                                                                                                                                                                            |
| 07  | [allocators_containers](core/module_07_allocators_containers/docs.md)           | allocator interface, alloc/free/create/destroy, ownership, ArrayList, hash maps, nested containers, arena, fixed-buffer and buffer-first allocators, allocation-failure testing, SafeAllocator leak reports, managed vs unmanaged, sorting with comparators and context, binary search, PriorityQueue, array hash maps and insertion order, EnumArray and EnumSet, recursive types and functions                                                                                        |
| 08  | [comptime_generics](core/module_08_comptime_generics/docs.md)                   | comptime parameters, blocks and lookup tables, functions returning types, generic containers, anytype and @TypeOf, inline for, inline switch prongs, @compileError, inline fn and comptime-known results, noinline, @inComptime, comptime var and inline while, std.StaticStringMap, @compileLog                                                                                                                                                                                        |
| 09  | [reflection_interfaces](core/module_09_reflection_interfaces/docs.md)           | @typeInfo, @field, @hasDecl/@hasField, enum reflection, @This, tagged-union and vtable interfaces, @fieldParentPtr, function reflection with @call                                                                                                                                                                                                                                                                                                                                      |
| 10  | [io_programs](core/module_10_io_programs/docs.md)                               | std.Io Writer/Reader interfaces, formatted printing and parsing, custom format methods, buffering and flush, files and directories, args and environment, JSON, main with std.process.Init and exit codes                                                                                                                                                                                                                                                                               |
| 11  | [cli_tools](core/module_11_cli_tools/docs.md)                                   | terminal colors and TTY detection, NO_COLOR and CLICOLOR_FORCE, struct-driven flag parsing and help text, subcommands as tagged unions, running child processes, pipes, working directory and environment, std.log filtering and scoped loggers                                                                                                                                                                                                                                         |
| 12  | [c_interop](core/module_12_c_interop/docs.md)                                   | C type primitives and targets, extern and export functions, variadic functions, C strings and std.mem.span, C pointers, extern structs, unions and enums, callbacks with callconv(.c), opaque handles, ownership across the C boundary, wrapping a C library                                                                                                                                                                                                                            |
| 13  | [concurrency](core/module_13_concurrency/docs.md)                               | std.Thread spawn and join, std.atomic.Value, atomic builtins and compare-and-swap, acquire/release ordering, threadlocal and single-threaded builds, Io.Mutex and Io.Condition, io.async/io.concurrent and futures, Io.Group and Io.Event, cancelation, worker pools on std.Io.Queue                                                                                                                                                                                                    |
| 14  | [data_oriented](core/module_14_data_oriented/docs.md)                           | bit counting and scanning builtins, byte swaps and bit reversal, packed structs and packed unions with @bitCast, @Vector with @splat, @reduce, @select and @shuffle, std.MultiArrayList and struct-of-arrays, generational handles, std.debug.assert and @branchHint, type construction with @Int, @Struct, @Enum, @Union, @Tuple, @Pointer and @Fn, zero-bit types, void sets and array hash maps                                                                                      |
| 15  | [build_system](core/module_15_build_system/docs.md)                             | build steps and step dependencies, run steps with passthrough arguments, private and public modules, test steps, build options and options modules, @import("builtin") and comptime target branching, std.Target queries, @embedFile and comptime tables, ZON parsing and serialization, path dependencies in build.zig.zon, cross-compilation and custom install directories, build-time code generation, WriteFile steps, compiling C sources, WebAssembly modules, release pipelines |
| 16  | [testing_debugging](core/module_16_testing_debugging/docs.md)                   | test declarations and discovery, doctests, skipping and filtering tests, custom test helpers, mutation testing, fuzzing with std.testing.fuzz and Smith, @src and source locations, error builtins and error return traces, panic handlers and @trap, result location semantics and faulty default field values, build.zig test steps                                                                                                                                                   |
| 17  | [networking_time](core/module_17_networking_time/docs.md)                       | clocks, timestamps and durations, measuring and sleeping, timeouts and deadlines with Io.Timeout and Io.Select, seeded and secure randomness, exponential backoff with jitter, reservoir sampling and token buckets, IPv4 and IPv6 addresses and subnets, TCP listen, accept and connect on loopback, length-prefixed framing, HTTP servers and clients with std.http, concurrent servers with Io.Group, idle timeouts and graceful shutdown                                            |

## Layout

Each module lives in its own folder under `core/`, with one folder per task:

```
core/
  module_NN_<name>/
    docs.md                 # links to read before and while solving
    tasks/
      tNN_<slug>/
        README.md           # task requirements and docs
        solution.zig        # stub to implement
        solution_test.zig   # tests
        c/                  # optional: C sources (*.c) and api.h, imported as @import("c")
        project/            # optional: a separate Zig project that the tests build and run
```

Tests can `@import("task_env")` for `zig_exe`, the path of the running Zig compiler, and `task_dir`,
the absolute path of the task folder. Tests of a task with a `project/` folder run `zig build` or
`zig test` on it and are never cached, since Zig cannot track the project files as test inputs.

## Workflow

1. Read the module's `docs.md`.
2. Open a task's `README.md`.
3. Replace every `@panic("TODO")` in `solution.zig` with an implementation. In a task with a
   `project/` folder, complete the project files its `README.md` names instead (for example
   `project/build.zig`); some of these tasks have no `solution.zig`.
4. Run the task's tests until they pass.

Unsolved tasks fail with a `TODO` panic or a failing assertion.

## Usage

```sh
zig build test                        # run all task tests
zig build test -Dmodule=01            # run tests of one module
zig build test -Dmodule=01 -Dtask=03  # run tests of one task
zig build check                       # compile all tests without running them
```

## Formatting

Code is formatted with the official formatter, `zig fmt`, which ships with the compiler and has no
options to configure:

```sh
zig fmt core/                                       # format every .zig file in place
zig fmt core/module_02_control_flow/                # format one module
zig fmt --check core/                               # list unformatted files, exit 1 if any
```

ZLS runs the same formatter, so enabling format-on-save in the editor keeps files formatted. A
trailing comma after the last item of a list makes `zig fmt` put each item on its own line; without
it, the list is joined onto one line, however long that line gets.

Markdown files are formatted with [Prettier](https://prettier.io/), using the settings in
`.prettierrc.json`. Two hooks keep them formatted:

- the git pre-commit hook in `.githooks/` formats staged `.md` files. Enable it once per clone with
  `git config core.hooksPath .githooks`;
- the Claude Code hook in `.claude/settings.json` formats each `.md` file Claude creates or edits.

```sh
npx prettier --write "**/*.md"                    # format every Markdown file by hand
```

## Review

The Claude Code skill in `.claude/skills/zig-review/` reviews solved tasks: `zig fmt`, naming
conventions, use of features from later modules, and possible simplifications.

```sh
/zig-review           # solutions changed on the current branch
/zig-review 02        # one module
/zig-review 02 07     # one task
```

## Cheat sheets

A solved module can get a `cheatsheet.md` next to its `docs.md`. It is a quick reference to every
language construct, builtin and std API the module uses, plus closely related essentials, with each
fact checked against Zig `0.17.1`. The skill in `.claude/skills/zig-cheatsheet/` writes or updates
one:

```sh
/zig-cheatsheet 01    # writes core/module_01_basics/cheatsheet.md
```

All existing module cheat sheets combine into one minimal HTML page, `core/cheatsheet.html`, with
the same content. The page is generated and not tracked in git, so build it after cloning. The skill
in `.claude/skills/zig-cheatsheet-html/` rebuilds it; the script runs on its own too:

```sh
/zig-cheatsheet-html                                  # rebuilds core/cheatsheet.html
python3 .claude/skills/zig-cheatsheet-html/build.py   # the same, without Claude Code
```
