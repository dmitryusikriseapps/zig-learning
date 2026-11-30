# T08: Args and Environment

## Description

Build a program configuration from defaults, environment variables and command-line arguments.

## Requirements

- `Config{ verbose: bool = false, count: u32 = 1, name: []const u8 = "world", color: bool = true }` holds the configuration.
- `ArgsError = error{ UnknownFlag, MissingValue, InvalidCount }`.
- `parseArgs(base: Config, args: []const []const u8) ArgsError!Config` returns `base` updated by `args`, which excludes the program name:
  - `-v` and `--verbose` set `verbose`.
  - `--count <n>` and `--count=<n>` set `count`; `n` is a decimal `u32` of at least `1`, otherwise `error.InvalidCount`.
  - `--name <s>` and `--name=<s>` set `name`.
  - `--color` and `--no-color` set `color` to `true` and `false`.
  - `--count` or `--name` as the last argument returns `error.MissingValue`.
  - Any other argument returns `error.UnknownFlag`.
  - Later arguments override earlier ones.
- `EnvError = error{InvalidCount}`.
- `applyEnv(base: Config, env: *const std.process.Environ.Map) EnvError!Config` returns `base` updated by the environment:
  - `APP_VERBOSE` set to `1` or `0` sets `verbose` to `true` or `false`; other values are ignored.
  - `APP_COUNT` sets `count` with the same rules as `--count`.
  - A non-empty `APP_NAME` sets `name`.
  - A non-empty `NO_COLOR` sets `color` to `false`.
- `ResolveError = ArgsError || EnvError`.
- `resolve(args: []const []const u8, env: *const std.process.Environ.Map) ResolveError!Config` applies the environment to the defaults, then the arguments.
- `name` points into `args`, `env` or a string literal; nothing is allocated.

## Docs

- [Merging Error Sets](https://ziglang.org/documentation/0.17.1/#Merging-Error-Sets)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [std.process.Environ.Map](https://ziglang.org/documentation/0.17.1/std/#std.process.Environ.Map)
- [std.process.Environ.Map.get](https://ziglang.org/documentation/0.17.1/std/#std.process.Environ.Map.get)
- [std.process.Args](https://ziglang.org/documentation/0.17.1/std/#std.process.Args)
- [std.mem.eql](https://ziglang.org/documentation/0.17.1/std/#std.mem.eql)
- [std.mem.startsWith](https://ziglang.org/documentation/0.17.1/std/#std.mem.startsWith)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)

## Done When

- `zig build test -Dmodule=10 -Dtask=08` passes.
