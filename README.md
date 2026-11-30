# zig-learning

Exercises for learning [Zig](https://ziglang.org/).

## Requirements

- Zig `0.17.1`
- ZLS `0.17.0` (optional, for editor support)

## Layout

Each task lives in its own folder under `core/`:

```
core/
  module_01_<topic>/
    tasks/
      t01_<name>/
        solution.zig
        solution_test.zig
```

## Usage

```sh
zig build test                        # run all task tests
zig build test -Dmodule=01            # run tests of one module
zig build test -Dmodule=01 -Dtask=03  # run tests of one task
zig build check                       # compile all tests without running them
```
