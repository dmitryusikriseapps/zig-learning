---
name: zig-review
description:
  Review solved tasks in this Zig learning repo, and fix the findings when asked. Finds bugs the
  tests miss, language features used incorrectly or out of scope (replacing them with the right
  feature from the current or earlier modules), and zig fmt, naming and style issues, without
  rewriting algorithms that work. Use when the user asks to review, check or critique their
  solutions, a task, a module, or the current branch (e.g. "review module 02", "review t07",
  "/zig-review 02 07"), or to fix the findings of such a review.
argument-hint: "[NN [KK] | path]"
allowed-tools:
  Bash(zig fmt --check *), Bash(zig fmt --ast-check *), Bash(zig build test *), Bash(zig test *),
  Bash(git diff *), Bash(git show *), Bash(git merge-base *), Bash(git status *), Bash(git log *)
---

# Zig solution review

A single-pass review done by you directly: no subagents, no workflows.

Read the project rules in `CLAUDE.md` first. They apply to the review too: findings and suggested
fixes may only use features the user has already covered (see step 3).

## What the review is for

The solutions are the user's own work while learning Zig. The review exists to teach the language,
not to replace the user's code with yours. In order of importance:

1. **Bugs the tests miss.** Behavior the README requires that the code gets wrong for some input.
2. **Language features used incorrectly.** A construct that is out of scope, or that works against
   the feature meant for the job when that feature is in scope: comparing an error union with `==`
   instead of `catch |err|`, a flag variable where `catch |e| return e` or `orelse` says it,
   `return` nested inside a `return` expression, an explicit error set in a task about inferred
   ones. Replace it with the right feature from the current or earlier modules.
3. **Shortcuts that come from the language.** A shorter form that uses a language feature better
   (`!x` for `x == false`, dropping a redundant `@as`, iterating a slice instead of a manual
   counter, dead code such as an `errdefer` after the last `try`). See
   [references/simplifications.md](references/simplifications.md).
4. **`zig fmt`, naming and style.** See [references/style.md](references/style.md).

**Leave working algorithms alone.** If the code is correct, keep its approach: loop direction,
initial values, the order of steps, how the work is split into helpers, early `return` vs. a flag
with `break`, special cases that are redundant but correct. Don't suggest a different algorithm or a
refactor (extracting helpers for duplication, merging or splitting functions) just because it would
be shorter or more elegant. When you're unsure whether a change is about the language or about the
algorithm, leave it out.

## 1. Resolve the targets

Arguments (`$ARGUMENTS`):

- none: every `core/module_*/tasks/*/solution.zig` that differs from `main`, committed or not:
  `git diff --name-only $(git merge-base main HEAD) -- 'core/module_*/tasks/*/solution*.zig'` plus
  `git status --porcelain` for uncommitted ones.
- `NN`: every task of `core/module_NN_*`.
- `NN KK`: the single task `core/module_NN_*/tasks/tKK_*`.
- a path: that task folder or file.

Skip any function whose body still is `@panic("TODO")`: it's unsolved, and reviewing it would mean
solving it. If nothing is left to review, say so and stop.

For each task, note the module `NN` and task `KK` from the folder names, and keep the **base
version** of the files at hand: `git show $(git merge-base main HEAD):<path>`. The base
`solution.zig` is the stub: its signatures, parameter names and doc comments are given by the
project, not written by the user, so don't flag them.

## 2. Mechanical checks (run them, don't eyeball)

Run these on the target files and report the output as is:

```sh
zig fmt --check <files>                   # lists files zig fmt would change
zig build test -Dmodule=NN [-Dtask=KK]    # correctness
```

- Any file listed by `zig fmt --check` is a finding. Don't run `zig fmt` without `--check` during
  the review: it changes `solution.zig`. Offer it at the end instead.
- Report failing tests only for the reviewed tasks. Unsolved tasks fail with a `TODO` panic, which
  is expected.
- If `solution_test.zig` differs from its base, flag it so the user can confirm the change was
  intentional and no test was weakened or removed.

## 3. Build the allowed feature set

Follow [references/scope.md](references/scope.md): it says how to work out what's in scope for task
`KK` of module `NN`, and lists where commonly leaked features are introduced.

## 4. Review each solution

Read the task `README.md` (requirements and the features it's meant to practice), the tests, and the
solution, then go through:

1. **Bugs the tests miss.** Go through every README requirement and check the code against it, not
   against the tests. Look hardest at what tests often skip: the order in which errors are reported
   ("left to right", "validates X before Y", "the first error"), boundaries of the types involved
   (`minInt`/`maxInt`, `0`, empty input, one element), state left behind on error ("without
   advancing", "counters unchanged"), and first vs. last occurrence. For every suspected bug, write
   a scratch test in the scratchpad that imports a copy of `solution.zig` and run it with
   `zig test`; report the bug only if the test confirms it, with the failing input and the actual
   vs. expected result.
2. **Scope**: anything outside the allowed set from step 3, with the in-scope replacement.
3. **Language features**: constructs that misuse a feature or bypass the one meant for the job (see
   "What the review is for", item 2).
4. **Shortcuts**: [references/simplifications.md](references/simplifications.md).
5. **Naming and style**: [references/style.md](references/style.md).
6. **Other requirements**: README rules that aren't about behavior and that tests can't check, such
   as "uses optional captures", "handles errors with `catch`", "computed from the type, not written
   as a literal".

Respect the purpose of the task: if the README asks to practice a feature (labeled blocks in t07,
`defer` in t08…), don't suggest removing it, even if plain code would be shorter.

## 5. Report

Group findings by task, ordered by severity, each with `file:line`, the rule broken and a concrete
fix. Short before/after snippets for a specific line or block are fine: the task is already solved.
Every suggested fix must itself pass the scope check and keep the user's algorithm.

Severity:

- **must**: a confirmed bug, a failing test, a `zig fmt` failure, an out-of-scope feature, a
  naming-convention violation, an unmet README requirement.
- **should**: a misused language feature, or a shortcut from the language that removes noise.
- **nit**: taste, minor comment or wording issues.

End with a one-line summary per task (`t03: 2 should, 1 nit`, or `t03: clean`) and, if
`zig fmt --check` listed files, offer to run `zig fmt` on them. Don't change any file during the
review.

## 6. Fixing the findings

Only when the user asks for it (and per `CLAUDE.md`, after confirming what will change):

- Fix exactly the reported findings, nothing else. Make the smallest change that fixes each one.
- Keep the user's structure: names (except naming findings), helpers, loop shapes, comments and
  blank lines stay as they are. A fix for an out-of-scope feature replaces only that feature with
  the in-scope one and keeps the surrounding logic.
- Afterwards run `zig fmt --check`, `zig build test`, and the scratch tests that confirmed bugs, and
  report the results.
