"""Writes sha256-unrolled.rivet: the original's Compress, round by round, in Rivet's spelling. It answers one
question: written the way the original is written, does the Rivet run as fast as the original? Each round of
the original is one line of `do … end`; Rivet takes one statement a line, so each becomes a block of lines.

    python3 tests/ports/rbx-cryptography/unrolled.py
"""
import re
from pathlib import Path

here = Path(__file__).resolve().parent
original = (here / "original/SHA256.luau").read_text()
body = original[original.index("for Position = Offset"):original.index("-- stylua: ignore end")]


def rename(text):
    text = re.sub(r"\b([SW])(\d+)\b", lambda m: m.group(1).lower() + m.group(2), text)
    text = text.replace("Position", "at").replace("Blocks", "blocks").replace("State", "state")
    return re.sub(r"\b(AB|BC|T1)\b", lambda m: m.group(1).lower(), text)


out = ["-- SHA-256's compression written out round by round, as the original writes it (unrolled.py writes",
       "-- this file from original/SHA256.luau). The rest is sha256.rivet's, with the state in a buffer.",
       "", "fn compress(blocks: buffer, from: int, upTo: int, state: buffer)",
       "    for block in 0..<(upTo - from) // 64", "        let at = from + block * 64"]
for line in body.splitlines()[1:]:
    line = rename(line.strip())
    if not line or line == "end":
        continue
    m = re.match(r"local (\w+) = (.*)$", line)
    if m:
        out.append(f"        let mut {m.group(1)} = {m.group(2)}")
        continue
    m = re.match(r"do (.*) end$", line)
    if m:
        out.append("        do")
        for part in m.group(1).split("; "):
            part = re.sub(r"^local (\w+) =", r"let \1 =", part)
            out.append(f"            {part}")
        out.append("        end")
        continue
    m = re.match(r"buffer\.writeu32\(state, (\d+), (.*)\)$", line)
    if m:
        out.append(f"        buffer.writeu32(state, {m.group(1)}, {m.group(2)})")
        continue
    raise SystemExit(f"not read: {line}")
out += ["    end", "end", ""]

rest = (here / "sha256.rivet").read_text()
rest = rest[rest.index("let tail = buffer.create(128)"):]
rest = rest.replace(
    "    let mut state = [iv[1], iv[2], iv[3], iv[4], iv[5], iv[6], iv[7], iv[8]]\n",
    "    let state = buffer.create(32)\n    for i in 1..=8\n        buffer.writeu32(state, (i - 1) * 4, iv[i])\n    end\n")
rest = rest.replace(", mut state)", ", state)")
rest = rest.replace("bit32.byteswap(state[i])", "bit32.byteswap(buffer.readu32(state, (i - 1) * 4))")
head = (here / "sha256.rivet").read_text()
consts = head[head.index("const IV_256"):head.index("-- The message schedule")]
(here / "sha256-unrolled.rivet").write_text("\n".join(out) + "\n" + consts + rest)
print(f"wrote sha256-unrolled.rivet, {len(out)} lines of compress")
