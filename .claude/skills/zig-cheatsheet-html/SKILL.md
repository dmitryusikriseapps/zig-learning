---
name: zig-cheatsheet-html
description:
  Build one combined HTML cheat sheet, core/cheatsheet.html, from every module cheat sheet that
  exists (core/module_NN_*/cheatsheet.md) in this Zig learning repo. Plain Markdown-to-HTML, same
  content, minimal styling. Use when the user asks for the total, combined, full or HTML cheat
  sheet, or to rebuild it after a module cheat sheet changed (e.g. "/zig-cheatsheet-html").
---

# Combined HTML cheat sheet

Output: `core/cheatsheet.html`, one self-contained page (inline CSS, no JavaScript, no external
assets) that opens straight from disk. It is generated, so `.gitignore` excludes it: never commit
it.

## Build

```sh
python3 .claude/skills/zig-cheatsheet-html/build.py
```

The script, [build.py](build.py), uses the Python standard library only. It:

- takes every `core/module_*/cheatsheet.md` that exists, in module order, and skips modules without
  one;
- converts each one as is: no rewording, merging or reordering. Each module's `#` title becomes a
  section heading, and every heading below it moves down one level;
- adds only a page title and a list of links to the module sections;
- handles the Markdown subset the cheat sheets use: `#` headings, paragraphs, `-` lists (nested by
  two-space indents, with continuation lines), fenced code blocks, pipe tables with `\|` escapes,
  inline code and links;
- colors the syntax of ` ```zig ` code blocks with a small built-in tokenizer (comments, strings,
  numbers, keywords, operators, builtins, types, function calls, fields, enum literals, error names,
  labels), at build time, as CSS classes with light and dark palettes. Other code blocks and inline
  code stay plain.

Any other Markdown (ordered lists, blockquotes, emphasis, images, raw HTML, horizontal rules) stops
the build with an error naming the file and line, so nothing is silently dropped.

## Rules

- Never edit the module cheat sheets to suit the converter, and never edit `core/cheatsheet.html` by
  hand: it is regenerated from the Markdown sources.
- If the build fails on a construct a cheat sheet legitimately uses, extend `build.py` to support it
  in the same minimal style (plain HTML, no extra features), then rebuild.
- Keep the page minimal: no scripts, external assets, search or other features. Highlighting stays
  in `build.py`, with no third-party libraries. If a snippet is colored wrongly, fix the tokenizer;
  highlighting must never change the code text.

## Report

Give the output path and the list of cheat sheets the script reports including. If the build failed,
quote the error.
