# CLAUDE.md

## About me

Software engineer with 10+ years in web and mobile development, learning Zig. Assume strong general
programming knowledge; Zig specifics are what's new.

## Project

Educational exercises for learning Zig (`0.17.1`). Structure, workflow and build commands are in
[README.md](README.md). Each task's `solution.zig` holds `@panic("TODO")` stubs I implement myself;
`solution_test.zig` holds the tests. Tasks with a `project/` folder have their stubs in the project
files their `README.md` names (e.g. `project/build.zig`).

## Rules

- **No ready solutions without confirmation.** Don't fill in `solution.zig` or `project/` stubs or
  show complete code that solves a task, not even in a chat reply, unless I explicitly ask for it
  and confirm. Hints, pointers to docs, relevant std APIs, and explanations of compiler errors or
  failing tests are fine. Small snippets that illustrate a language concept are fine when they don't
  solve the task.
- **Explanations:** short and to the point, no filler. Skip beginner framing and basics of general
  programming; focus on how Zig does it and why. Comparisons to other languages are welcome where
  they help.
- **Stay within learned material.** Modules are sequential (see the table in README.md), and so are
  tasks within a module. When helping with task tKK of module NN, use only language features and std
  APIs from earlier modules, from tasks t01..tKK of module NN, and from that module's `docs.md`
  sections for those tasks. Never use anything from later tasks or modules (e.g. no enums in module
  02, no `unreachable` before t09 of module 02), not in hints and not in code. Check the task list
  and module table before suggesting a feature. If a later feature would clearly fit better, at most
  mention that it comes later, without relying on it.
- **Implementation requests:** before changing task code (`solution.zig` or `project/` files), state
  what you're about to change and wait for my confirmation. Other project files (docs, config,
  CLAUDE.md, etc.) can be edited directly when asked.
