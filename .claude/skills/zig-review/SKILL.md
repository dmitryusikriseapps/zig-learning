---
name: zig-review
description:
  Review solved tasks in this Zig learning repo. Checks zig fmt formatting, official Zig naming and
  style conventions, that solutions only use features from the current and earlier modules/tasks,
  and what can be simplified. Use when the user asks to review, check or critique their solutions, a
  task, a module, or the current branch (e.g. "review module 02", "review t07", "/zig-review 02
  07").
argument-hint: "[NN [KK] | path]"
allowed-tools:
  Bash(zig fmt --check *), Bash(zig fmt --ast-check *), Bash(zig build test *), Bash(git diff *),
  Bash(git show *), Bash(git merge-base *), Bash(git status *), Bash(git log *)
---

# Zig solution review

A single-pass review done by you directly: no subagents, no workflows. The project is educational,
so aim to catch everything listed in the checklists below, but don't hunt for exotic edge cases
beyond them.

Read the project rules in `CLAUDE.md` first. They apply to the review too: findings and suggested
fixes may only use features the user has already covered (see step 3).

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

- Any file listed by `zig fmt --check` is a finding. Don't run `zig fmt` without `--check`: it
  changes `solution.zig`, which needs the user's confirmation. Offer it at the end instead.
- Report failing tests only for the reviewed tasks. Unsolved tasks fail with a `TODO` panic, which
  is expected.
- If `solution_test.zig` differs from its base, flag it so the user can confirm the change was
  intentional and no test was weakened or removed.

## 3. Build the allowed feature set

Follow [references/scope.md](references/scope.md): it says how to work out what's in scope for task
`KK` of module `NN`, and lists where commonly leaked features are introduced.

## 4. Review each solution

Read the task `README.md` (requirements and the features it's meant to practice) and the solution,
then go through:

1. **Scope**: anything outside the allowed set from step 3.
2. **Naming and style**: [references/style.md](references/style.md).
3. **Simplifications**: [references/simplifications.md](references/simplifications.md).
4. **Requirements**: behavior the README asks for that the tests don't cover (e.g. "computed from
   the type, not written as a literal", "returns `null` when…"). Tests passing doesn't prove these.

Respect the purpose of the task: if the README asks to practice a feature (labeled blocks in t07,
`defer` in t08…), don't suggest removing it as a simplification, even if plain code would be
shorter. Mention the shorter form at most as a side note.

## 5. Report

Group findings by task, ordered by severity, each with `file:line`, the rule broken and a concrete
fix. Short before/after snippets for a specific line or block are fine: the task is already solved.
Every suggested fix must itself pass the scope check.

Severity:

- **must**: `zig fmt` failure, failing test, out-of-scope feature, naming-convention violation,
  unmet README requirement.
- **should**: a simplification that removes noise or duplication, or reads clearly better.
- **nit**: taste, minor comment or wording issues.

End with a one-line summary per task (`t03: 2 should, 1 nit`, or `t03: clean`) and, if
`zig fmt --check` listed files, offer to run `zig fmt` on them. Don't change any file during the
review.
