---
name: zig-cheatsheet
description:
  Write or update the cheat sheet of a module in this Zig learning repo: a single reference page
  with every language construct, builtin and std API the module's tasks use, plus closely related
  essentials, verified against Zig 0.17.1. Use when the user asks for a cheat sheet, crib, summary
  or quick reference of a module (e.g. "cheat sheet for module 02", "/zig-cheatsheet 03").
argument-hint: "NN"
allowed-tools:
  Bash(zig test *), Bash(zig env), Bash(zig version), Bash(git show *), Bash(git merge-base *),
  Bash(grep *)
---

# Module cheat sheet

Output: `core/module_NN_<name>/cheatsheet.md`. If it exists, update it in place: keep its structure,
fix what's wrong, add what's missing.

The model to follow for layout and tone is
[core/module_01_basics/cheatsheet.md](../../../core/module_01_basics/cheatsheet.md). For module 01
itself, treat it as the previous version.

Read `CLAUDE.md` first: the reader is a senior engineer new to Zig, and the scope and no-solutions
rules apply to the cheat sheet too.

## 1. Resolve the module

`$ARGUMENTS` is the module number `NN`. Without it, ask which module.

Check for unsolved tasks: `grep -l '@panic("TODO")' core/module_NN_*/tasks/*/solution.zig`. If any
are listed, say which ones and ask before going on: a cheat sheet can give away a solution. If the
user goes on, keep every example unrelated to those tasks.

## 2. Inventory

Read, for the module:

- its row in the module table of `README.md` and its `docs.md`;
- every task's `README.md` (Requirements and Docs links);
- every task's `solution.zig` and `solution_test.zig`.

List every construct they use or ask for: keywords, operators, builtins, std APIs, types, literal
forms, test helpers, and the compiler errors or illegal behavior the requirements steer around
("without overflowing", "computed from the type"). Every item on this list must end up in the cheat
sheet.

Then add related essentials, sparingly: the rest of the same family (`@subWithOverflow` next to
`@addWithOverflow`, `@floor` next to `@round`), and gotchas from the langref sections that `docs.md`
and the task READMEs link to. Each extra gets one table row or one line, without its own example.
Leave out what is exotic, belongs to another topic, or wouldn't be looked up again.

## 3. Scope

Only features from modules `01`..`NN`. Examples may not use anything from a later module (no `if` in
module 01, no slices in module 03), except what the module's own stubs and tests already use (e.g.
`try` in tests). To check where a feature is introduced, use the landmarks table and `grep` command
in [../zig-review/references/scope.md](../zig-review/references/scope.md).

A later feature may get one short pointer at most, when its absence would mislead ("`std.math.add`
returns an error instead of overflowing: module 03"). No later feature gets its own section.

## 4. Verify (no fact from memory)

Zig changes between versions; write down only what 0.17.1 actually does.

- Source of truth: the local language reference, `<lib_dir>/../../doc/langref.html` (`lib_dir` from
  `zig env`), and the std sources in `std_dir`. Convert the langref to text once in the scratchpad
  and read the sections you need.
- Compile every code snippet: assemble the snippets into test files in the scratchpad (statements
  inside `test { … }`, with `expectEqual` checks for every `// == value` comment) and run
  `zig test`.
- Every quoted compiler error and panic message must come from an actual run, copied verbatim.
- Never write to the project while verifying, only to the scratchpad.

## 5. Write

Structure:

- `# Module NN cheat sheet: <Name>`, then one line with the Zig version and the langref link.
- Sections by topic, not by task, ordered from foundations to details. Follow the module 01 sheet
  where topics overlap (files and tests, variables, types, …).
- End with an operator precedence table if the module adds operators.

Each section: a code block or a table, then a few bullets for traps. An entry says what the thing
does and, if there is one, the trap and its fix.

Length: about 150 lines for a 10-task module, 200 at most. If the sheet is over budget, cut related
extras first, then merge sections, then shorten bullets. Never cut an item from the inventory.

Brevity rules:

- Each fact appears once: in a table row, a code comment or a bullet, never in two of them. A bullet
  doesn't repeat what the table or code above it already shows.
- Prefer a code comment to a bullet: `@as(u8, 0) -% 1 // 255`. One example per idiom.
- Bullets are one line where possible, two at most, and only for traps and rules that aren't visible
  in the code.
- Skip anything an experienced engineer infers from the syntax (what `pub`, `const` or `&` mean).
  Keep what differs from mainstream languages or is easy to forget.
- Quote a compiler error only when it's common and its wording doesn't point to the fix. Otherwise
  state the rule.
- A topic with fewer than three entries joins a neighboring section.
- No filler: no section intros, no history, no beginner explanations.

Style:

- Tables for families (operators, casts, builtins); code blocks for syntax and idioms.
- Comparisons with C, JS, Kotlin, etc. only where they prevent a mistake (precedence, division).
- Generic examples: never copy a task's solution, even a solved one.
- In tables, escape `|` inside code as `\|`.

## 6. Report

Say where the file is, list the sections in one line, and mention anything left out on purpose or
anything the langref and the compiler disagreed on.
