#!/usr/bin/env python3
"""Combine every core/module_*/cheatsheet.md into one HTML page: core/cheatsheet.html.

Standard library only. Converts the Markdown subset the cheat sheets use: ATX headings, paragraphs,
bullet lists (nested by two-space indents, with continuation lines), fenced code blocks, pipe tables
(with `\\|` escapes), inline code and links. Anything else stops the build with an error, so the page
never silently drops or garbles content. Code blocks marked `zig` get syntax colors from a small
built-in tokenizer; other code blocks stay plain.
"""

import html
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUTPUT = ROOT / "core" / "cheatsheet.html"

CSS = """
:root { color-scheme: light dark; --fg: #1f2328; --muted: #59636e; --bg: #fff; --code-bg: #f3f4f6; --line: #d8dee4; --link: #0969da;
  --hl-comment: #6e7781; --hl-keyword: #cf222e; --hl-string: #0a3069; --hl-number: #0550ae; --hl-builtin: #8250df; --hl-type: #953800; --hl-field: #116329; }
@media (prefers-color-scheme: dark) {
  :root { --fg: #e6edf3; --muted: #9198a1; --bg: #0d1117; --code-bg: #161b22; --line: #30363d; --link: #4493f8;
    --hl-comment: #9198a1; --hl-keyword: #ff7b72; --hl-string: #a5d6ff; --hl-number: #79c0ff; --hl-builtin: #d2a8ff; --hl-type: #ffa657; --hl-field: #7ee787; }
}
body { margin: 0 auto; max-width: 60rem; padding: 2rem 1.25rem 4rem; color: var(--fg); background: var(--bg);
  font: 16px/1.55 -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; }
h1 { font-size: 1.9rem; margin: 0 0 1rem; }
h2 { font-size: 1.5rem; margin: 3.5rem 0 0.5rem; padding-bottom: 0.3rem; border-bottom: 1px solid var(--line); }
h3 { font-size: 1.15rem; margin: 2rem 0 0.5rem; }
a { color: var(--link); text-decoration: none; }
a:hover { text-decoration: underline; }
p, ul, table, pre { margin: 0 0 1rem; }
ul { padding-left: 1.4rem; }
li { margin: 0.2rem 0; }
li > ul { margin: 0.2rem 0 0; }
code, pre { font: 0.875em/1.5 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; }
code { background: var(--code-bg); padding: 0.1em 0.3em; border-radius: 4px; }
pre { background: var(--code-bg); padding: 0.8rem 1rem; border-radius: 6px; overflow-x: auto; }
pre code { background: none; padding: 0; font-size: 1em; }
table { border-collapse: collapse; display: block; overflow-x: auto; }
th, td { border: 1px solid var(--line); padding: 0.35rem 0.7rem; text-align: left; vertical-align: top; }
th { background: var(--code-bg); }
nav ul { list-style: none; padding: 0; }
.c { color: var(--hl-comment); }
.k, .o { color: var(--hl-keyword); }
.s { color: var(--hl-string); }
.n { color: var(--hl-number); }
.b, .f { color: var(--hl-builtin); }
.t { color: var(--hl-type); }
.p { color: var(--hl-field); }
.l { color: var(--hl-field); font-style: italic; }
""".strip()

LINK = re.compile(r"\[([^\]]+)\]\(([^)\s]+)\)")
CODE_SPAN = re.compile(r"(`+)(.+?)\1")
LIST_ITEM = re.compile(r"^( *)- (.*)$")
HEADING = re.compile(r"^(#{1,6}) (.+)$")
TABLE_SEPARATOR = re.compile(r"^\|(\s*:?-+:?\s*\|)+\s*$")
UNSUPPORTED = [
    (re.compile(r"^\s*\d+[.)] "), "ordered list"),
    (re.compile(r"^\s*>"), "blockquote"),
    (re.compile(r"^\s*[*+] "), "list marker other than '-'"),
    (re.compile(r"^(\*{3,}|-{3,}|_{3,})\s*$"), "horizontal rule"),
    (re.compile(r"^\s*<"), "raw HTML"),
]

# Zig highlighting: a lexer-level approximation, good enough for snippets that don't compile alone.
# fmt: off
ZIG_KEYWORDS = {
    "addrspace", "align", "allowzero", "and", "anyframe", "anytype", "asm", "break", "callconv",
    "catch", "comptime", "const", "continue", "defer", "else", "enum", "errdefer", "error",
    "export", "extern", "fn", "for", "if", "inline", "linksection", "noalias", "noinline",
    "nosuspend", "opaque", "or", "orelse", "packed", "pub", "resume", "return", "struct",
    "suspend", "switch", "test", "threadlocal", "try", "union", "unreachable", "var",
    "volatile", "while"
}
ZIG_LITERALS = {"true", "false", "null", "undefined"}
ZIG_TYPES = {
    "isize", "usize", "c_char", "c_short", "c_ushort", "c_int", "c_uint", "c_long", "c_ulong",
    "c_longlong", "c_ulonglong", "c_longdouble", "f16", "f32", "f64", "f80", "f128", "bool",
    "anyopaque", "void", "noreturn", "type", "anyerror", "comptime_int", "comptime_float"
}
# fmt: on
ZIG_TOKEN = re.compile(
    r"""(?P<comment>//[^\n]*)
    |(?P<string>\\\\[^\n]*|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])+')
    |(?P<ident>@"(?:\\.|[^"\\\n])*")
    |(?P<builtin>@[A-Za-z_]\w*)
    |(?P<number>\b(?:0x[0-9a-fA-F_]+(?:\.[0-9a-fA-F_]+)?(?:[pP][-+]?\d+)?|0o[0-7_]+|0b[01_]+
        |\d[\d_]*(?:\.\d[\d_]*)?(?:[eE][-+]?\d+)?)\b)
    |(?P<word>[A-Za-z_]\w*)
    |(?P<operator>[-+*/%=!<>&|^~?]+|\.\.\.?)""",
    re.VERBOSE,
)


def classify_word(code: str, start: int, end: int) -> str | None:
    """CSS class of the identifier or keyword at code[start:end], or None to leave it plain."""
    word = code[start:end]
    before = code[:start]
    after = code[end:]
    is_call = re.match(r"\s*\(", after) is not None

    # A name right after a single dot: field, method, enum literal or error name.
    if before.endswith(".") and not before.endswith(".."):
        is_member = re.search(r"[\w)\]?*\"']\.$", before) is not None
        if (
            not is_member
        ):  # `.name` on its own: a field in a literal, or an enum literal
            return "p" if re.match(r"\s*=(?![=>])", after) else "n"
        if is_call:
            return "f"
        if re.search(r"\berror\.$", before):
            return "n"
        return "t" if word[0].isupper() else "p"

    if word in ZIG_KEYWORDS:
        return "k"
    if word in ZIG_LITERALS:
        return "n"
    if word in ZIG_TYPES or re.fullmatch(r"[iu]\d+", word):
        return "t"
    if re.match(r":\s*(\{|while\b|for\b|switch\b|inline\b)", after) or re.search(
        r"\b(break|continue)\s+:$", before
    ):
        return "l"
    if re.match(r"\s*:(?!:)", after) and re.search(r"(^|\n|[{,])[ \t]*$", before):
        # `name:` at a line start or after `{` or `,`: a container field, unless inside parentheses
        code_only = re.sub(r'//[^\n]*|"(?:\\.|[^"\\\n])*"', "", before)
        if code_only.count("(") <= code_only.count(")"):
            return "p"
    if is_call:
        return "f"
    if word[0].isupper():
        return "t"
    return None


def highlight_zig(code: str) -> str:
    out: list[str] = []
    pos = 0
    for m in ZIG_TOKEN.finditer(code):
        out.append(html.escape(code[pos : m.start()]))
        pos = m.end()
        kind = m.lastgroup or ""  # every alternative is a named group
        if kind == "word":
            cls = classify_word(code, m.start(), m.end())
        else:
            classes = {
                "comment": "c",
                "string": "s",
                "builtin": "b",
                "number": "n",
                "operator": "o",
            }
            cls = classes.get(kind)
        text = html.escape(m.group())
        out.append(f'<span class="{cls}">{text}</span>' if cls else text)
    out.append(html.escape(code[pos:]))
    return "".join(out)


class BuildError(Exception):
    pass


def inline(text: str, where: str) -> str:
    """Render code spans and links; escape everything else."""
    out: list[str] = []
    pos = 0
    for m in CODE_SPAN.finditer(text):
        out.append(plain(text[pos : m.start()], where))
        out.append(
            f"<code>{html.escape(m.group(2).strip() if m.group(1) != '`' else m.group(2))}</code>"
        )
        pos = m.end()
    out.append(plain(text[pos:], where))
    return "".join(out)


def plain(text: str, where: str) -> str:
    if "`" in text:
        raise BuildError(f"{where}: unmatched backtick")
    if re.search(r"!\[|\*\*|__|(^|\s)[*_]\S", text):
        raise BuildError(
            f"{where}: unsupported inline Markdown (emphasis or image) in: {text.strip()}"
        )
    out: list[str] = []
    pos = 0
    for m in LINK.finditer(text):
        out.append(html.escape(text[pos : m.start()]))
        out.append(f'<a href="{html.escape(m.group(2))}">{html.escape(m.group(1))}</a>')
        pos = m.end()
    out.append(html.escape(text[pos:]))
    return "".join(out)


def split_row(line: str) -> list[str]:
    cells = re.split(r"(?<!\\)\|", line.strip())[1:-1]
    return [c.strip().replace("\\|", "|") for c in cells]


def slug(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def convert(md: str, name: str, anchor_prefix: str) -> tuple[str, str]:
    """Return (title, html body) of one cheat sheet. Headings are demoted by one level."""
    lines = md.splitlines()
    out: list[str] = []
    title = ""
    i = 0

    def where() -> str:
        return f"{name}:{i + 1}"

    while i < len(lines):
        line = lines[i]

        if not line.strip():
            i += 1
            continue

        for pattern, what in UNSUPPORTED:
            if pattern.match(line):
                raise BuildError(f"{where()}: unsupported {what}: {line.strip()}")

        if line.startswith("```"):
            lang = line[3:].strip()
            body: list[str] = []
            i += 1
            while i < len(lines) and not lines[i].startswith("```"):
                body.append(lines[i])
                i += 1
            if i == len(lines):
                raise BuildError(f"{name}: unclosed code block")
            cls = f' class="language-{html.escape(lang)}"' if lang else ""
            code = chr(10).join(body)
            rendered = highlight_zig(code) if lang == "zig" else html.escape(code)
            out.append(f"<pre><code{cls}>{rendered}</code></pre>")
            i += 1
            continue

        m = HEADING.match(line)
        if m:
            level = len(m.group(1))
            text = m.group(2).strip()
            if level == 1:
                if title:
                    raise BuildError(f"{where()}: second top-level heading")
                title = text
                out.append(f'<h2 id="{anchor_prefix}">{inline(text, where())}</h2>')
            else:
                tag = f"h{min(level + 1, 6)}"
                out.append(
                    f'<{tag} id="{anchor_prefix}-{slug(text)}">{inline(text, where())}</{tag}>'
                )
            i += 1
            continue

        if line.startswith("|"):
            if i + 1 >= len(lines) or not TABLE_SEPARATOR.match(lines[i + 1]):
                raise BuildError(f"{where()}: table without a separator row")
            header = split_row(line)
            rows: list[list[str]] = []
            i += 2
            while i < len(lines) and lines[i].startswith("|"):
                rows.append(split_row(lines[i]))
                i += 1
            parts: list[str] = ["<table>", "<thead><tr>"]
            parts += [f"<th>{inline(c, name)}</th>" for c in header]
            parts.append("</tr></thead><tbody>")
            for row in rows:
                if len(row) != len(header):
                    raise BuildError(
                        f"{name}: table row has {len(row)} cells, header has {len(header)}"
                    )
                parts.append(
                    "<tr>"
                    + "".join(f"<td>{inline(c, name)}</td>" for c in row)
                    + "</tr>"
                )
            parts.append("</tbody></table>")
            out.append("".join(parts))
            continue

        if LIST_ITEM.match(line):
            # Collect items as (depth, text); continuation lines join the previous item.
            items: list[tuple[int, str]] = []
            while i < len(lines) and lines[i].strip():
                m = LIST_ITEM.match(lines[i])
                if m:
                    indent = len(m.group(1))
                    if indent % 2:
                        raise BuildError(
                            f"{where()}: list indent must be a multiple of 2"
                        )
                    items.append((indent // 2, m.group(2).strip()))
                elif lines[i].startswith(" ") and items:
                    items[-1] = (items[-1][0], f"{items[-1][1]} {lines[i].strip()}")
                else:
                    break
                i += 1
            out.append(render_list(items, name))
            continue

        para: list[str] = []
        start = i
        while i < len(lines) and lines[i].strip():
            if (
                lines[i].startswith(("```", "|", "#"))
                or LIST_ITEM.match(lines[i])
                or any(p.match(lines[i]) for p, _ in UNSUPPORTED)
            ):
                break
            para.append(lines[i].strip())
            i += 1
        out.append(f"<p>{inline(' '.join(para), f'{name}:{start + 1}')}</p>")

    if not title:
        raise BuildError(f"{name}: no top-level '# ' heading")
    return title, "\n".join(out)


def render_list(items: list[tuple[int, str]], name: str) -> str:
    out: list[str] = ["<ul>"]
    depth = 0
    for n, (level, text) in enumerate(items):
        if level > depth + 1:
            raise BuildError(
                f"{name}: list item nested more than one level deeper: {text}"
            )
        if n > 0:
            if level > depth:
                out.append("<ul>")
            else:
                out.append("</li>")
                for _ in range(depth - level):
                    out.append("</ul></li>")
        out.append(f"<li>{inline(text, name)}")
        depth = level
    out.append("</li>")
    for _ in range(depth):
        out.append("</ul></li>")
    out.append("</ul>")
    return "".join(out)


def main() -> int:
    sheets = sorted(ROOT.glob("core/module_*/cheatsheet.md"))
    if not sheets:
        print("No core/module_*/cheatsheet.md files found.", file=sys.stderr)
        return 1

    sections: list[str] = []
    toc: list[str] = []
    try:
        for path in sheets:
            module = path.parent.name  # module_NN_name
            anchor = module.replace("_", "-")
            title, body = convert(
                path.read_text(encoding="utf-8"), str(path.relative_to(ROOT)), anchor
            )
            sections.append(f"<section>\n{body}\n</section>")
            toc.append(f'<li><a href="#{anchor}">{inline(title, module)}</a></li>')
    except BuildError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1

    page = "\n".join(
        [
            "<!DOCTYPE html>",
            '<html lang="en">',
            "<head>",
            '<meta charset="utf-8">',
            '<meta name="viewport" content="width=device-width, initial-scale=1">',
            "<title>Zig cheat sheet</title>",
            f"<style>\n{CSS}\n</style>",
            "</head>",
            "<body>",
            "<h1>Zig cheat sheet</h1>",
            "<nav><ul>" + "".join(toc) + "</ul></nav>",
            *sections,
            "</body>",
            "</html>",
            "",
        ]
    )
    _ = OUTPUT.write_text(page, encoding="utf-8")
    print(f"Wrote {OUTPUT.relative_to(ROOT)} from {len(sheets)} cheat sheets:")
    for path in sheets:
        print(f"  {path.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
