"""language.md, split into the sections of its mirror, the doc "Rivet's forms".

    python3 site/mirror.py                 # every section, as JSON: [{"key", "markdown"}]
    python3 site/mirror.py --changed OLD   # only the sections that differ from OLD, an earlier language.md,
                                           # and the keys of sections OLD had and language.md no longer has

A section is a `###` heading and what follows it, keyed by its `##` and `###` headings
("Built / Lines"); the text before the first `###` of a `##` is keyed by the `##` alone.
Links to files in the repository become links to them on GitHub, since the doc is not in it.
site/README.md says how a thread puts the changed sections into the doc.
"""
import json
import re
import sys
from pathlib import Path

REPO = "https://github.com/abidbmt/rivet-lang/blob/main/"


def sections(text):
    out, top, key, lines = [], "", "Title", []

    def flush():
        body = "\n".join(lines).strip("\n")
        if body:
            out.append({"key": key, "markdown": body})

    fence = False
    for line in text.splitlines():
        if line.startswith("```"):
            fence = not fence
        if not fence and line.startswith("## "):
            flush()
            top, key, lines = line[3:].strip(), line[3:].strip(), [line]
            continue
        if not fence and line.startswith("### "):
            flush()
            key, lines = f"{top} / {line[4:].strip()}", [line]
            continue
        lines.append(line)
    flush()
    for s in out:
        s["markdown"] = linked(joined(s["markdown"]))
    return out


def joined(markdown):
    """Each paragraph and list item on one line, as the doc holds it. In the file a sentence has a
    line of its own (tools/lines.py)."""
    out, fence = [], False
    for line in markdown.split("\n"):
        block = not line.strip() or re.match(r"\s*([-*+>] |\d+[.)] |[|#<]|```)", line)
        if not fence and not block and out and out[-1].strip() and not re.match(r"[|#<]|```", out[-1]):
            out[-1] += " " + line.strip()
        else:
            out.append(line)
        if line.startswith("```"):
            fence = not fence
    return "\n".join(out)


def linked(markdown):
    """Links to the repository's files, as links on GitHub: outside code only."""
    out, fence = [], False
    for line in markdown.split("\n"):
        if line.startswith("```"):
            fence = not fence
        if not fence:
            parts = line.split("`")
            for i in range(0, len(parts), 2):
                parts[i] = re.sub(
                    r"\]\((?!https?:|#)([^)\s]+)\)", lambda m: f"]({REPO}{m.group(1)})", parts[i]
                )
            line = "`".join(parts)
        out.append(line)
    return "\n".join(out)


def main():
    here = Path(__file__).resolve().parent.parent
    now = sections((here / "language.md").read_text(encoding="utf-8"))
    if len(sys.argv) == 3 and sys.argv[1] == "--changed":
        before = {s["key"]: s["markdown"] for s in sections(Path(sys.argv[2]).read_text(encoding="utf-8"))}
        keys = {s["key"] for s in now}
        changed = [s for s in now if before.get(s["key"]) != s["markdown"]]
        gone = [k for k in before if k not in keys]
        print(json.dumps({"changed": changed, "gone": gone}, indent=1, ensure_ascii=False))
    else:
        print(json.dumps(now, indent=1, ensure_ascii=False))


main()
