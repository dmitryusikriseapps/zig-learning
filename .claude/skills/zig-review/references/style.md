# Naming and style

Source: the **Style Guide** section of the Zig 0.17.1 language reference
(<https://ziglang.org/documentation/0.17.1/#Style-Guide>, also in
`$(dirname $(readlink -f $(which zig)))/../doc/langref.html`). The compiler doesn't enforce any of
this, so it has to be checked by reading the code.

## Names

Roughly: `camelCaseFunction`, `TitleCaseType`, `snake_case_variable`. Precisely, in order:

1. A struct with 0 fields never meant to be instantiated is a **namespace**: `snake_case`.
2. A type or type alias: `TitleCase`. This includes aliases of primitive types (`const Digit = u4;`,
   not `const digit = u4;`).
3. Callable and returns `type`: `TitleCase` (`fn ShortList(comptime T: type) type`).
4. Otherwise callable: `camelCase`. This includes function aliases and variables holding function
   pointers (`const functionAlias = functionName;`).
5. Everything else: `snake_case`. Locals, `const` globals (`const max_steps = 64;`, not
   `MAX_STEPS`), parameters, struct fields, labels (`outer:`, `digit_loop:`).

Conventions from `std` that fill gaps:

- Enum fields and union tags: `snake_case` (`.little`, `.big`).
- Error names: `TitleCase` (`error.InvalidCharacter`).
- `comptime` type parameters: `TitleCase`, often a single letter (`T`).

Acronyms, initialisms and proper nouns are ordinary words, even when 2 letters long: `XmlParser`,
`readU32Be`, `parseId`, `ascii_digit`; not `XMLParser`, `parseID`.

Files: `snake_case.zig` for namespaces, `TitleCase.zig` for files with top-level fields.
Directories: `snake_case`.

## Names that say nothing

- Avoid `Value`, `Data`, `Context`, `Manager`, `State`, `utils`, `misc` in type names.
- Don't repeat the namespace: `json.Value`, not `json.JsonValue`. A file is a namespace too.
- No underscore prefixes (`_tmp`, `_count`): there are no private fields in Zig. Use a clearer or
  longer name instead; for keyword clashes use `@"name"`.
- Abbreviated names are fine in small inner scopes (`i`, `c`, `n`), longer ones at outer scopes.

## Layout (most is enforced by `zig fmt`)

- 4-space indentation, opening braces on the same line.
- Lists longer than 2 items: one item per line with a trailing comma (the trailing comma is what
  makes `zig fmt` keep the multiline layout).
- Lines: aim for 100 characters; `zig fmt` doesn't wrap them, so check by eye.

## Comments

- `///` doc comments above declarations, `//!` at the top of a file for the module, `//` for
  everything else (`///` above a statement inside a function doesn't compile).
- Doc comments: drop what the name already says. Use **assume** for invariants whose violation is
  unchecked illegal behavior, **assert** for safety-checked ones.
- Flag comments that restate the code, and stale comments left over from earlier attempts.
