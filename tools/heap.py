#!/usr/bin/env python3
"""What holds the memory of a game's scripts, and what grows: the game plays itself here for some minutes, and two looks at
all that Luau holds say which value holds how much, by the names in the code.

    python3 tools/heap.py examples/farm                       # minutes 3 and 12, three players
    python3 tools/heap.py examples/farm --at 3,30 --players 6
    python3 tools/heap.py examples/farm --of Fog              # and what keeps the destroyed Instances named Fog

Each thing counts for the shortest way that leads to it. A way reads from the outside in: `sides # waiting` is a loop of a
player's side, `^shown` a variable that a function keeps, `#` a place in a list or a map. The last lines weigh every Instance
of the test server, which no game holds: `REC`.

It plays at `-O0`, where a struct's table still names its fields. In a built game most structs are arrays, of half the size.

Luau can write down its heap but its program has no word for it, so this builds one that has, beside the tests' own (a few
minutes, once)."""

import argparse
import collections
import itertools
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEPTH = 9  # so many steps of a way are told

# `heapdump(minute)`: at the minutes RIVET_HEAP_AT names, the heap goes to a file in the folder RIVET_HEAP names.
SAYS = """void luaC_dump(lua_State* L, void* file, const char* (*categoryName)(lua_State* L, uint8_t memcat));
static int lua_heapdump(lua_State* L)
{
    std::string minute = std::to_string(luaL_checkinteger(L, 1));
    const char* at = getenv("RIVET_HEAP_AT");
    const char* folder = getenv("RIVET_HEAP");
    if (at && folder && ("," + std::string(at) + ",").find("," + minute + ",") != std::string::npos)
    {
        FILE* file = fopen((std::string(folder) + "/" + minute + ".json").c_str(), "w");
        luaC_dump(L, file, nullptr);
        fclose(file);
    }
    return 0;
}

static int lua_collectgarbage(lua_State* L)"""
CHANGES = {
    "CLI/src/Repl.cpp": [
        ("static int lua_collectgarbage(lua_State* L)", SAYS),
        ('{"collectgarbage", lua_collectgarbage},', '{"collectgarbage", lua_collectgarbage},\n        {"heapdump", lua_heapdump},'),
        ("int debugLevel = 1;", "int debugLevel = 2;"),
    ],
    # The names of what a function keeps, which Luau leaves out.
    "VM/src/lgcdebug.cpp": [
        (
            "            dumprefs(f, cl->l.uprefs, cl->nupvalues);\n",
            "            dumprefs(f, cl->l.uprefs, cl->nupvalues);\n"
            '            fprintf(f, "],\\"upnames\\":[");\n'
            "            for (int i = 0, first = 1; i < cl->nupvalues; ++i)\n"
            "                if (iscollectable(&cl->l.uprefs[i]))\n"
            "                {\n"
            '                    fprintf(f, "%s\\"%s\\"", first ? "" : ",", i < cl->l.p->sizeupvalues && cl->l.p->upvalues[i] ? '
            'getstr(cl->l.p->upvalues[i]) : "");\n'
            "                    first = 0;\n"
            "                }\n",
        ),
    ],
}


def luau() -> pathlib.Path:
    """The Luau that writes down its heap, built the first time."""
    said = subprocess.run(["sh", str(ROOT / "tools/build-luau.sh")], check=True, capture_output=True, text=True).stdout
    plain = pathlib.Path(said.split("RIVET_LUAU=")[1].strip()).parent.parent
    folder = plain.with_name(plain.name + "-heap")
    program = folder / "build/luau"
    made_of = pathlib.Path("rivet/made-of")  # what of the test server is in Rust, as build-luau.sh names it
    if not program.exists() or (folder / made_of).read_text() != (plain / made_of).read_text():
        shutil.rmtree(folder, ignore_errors=True)
        shutil.copytree(plain, folder, ignore=shutil.ignore_patterns("build", ".git", "target"))
        for name, changes in CHANGES.items():
            text = (folder / name).read_text()
            for old, new in changes:
                if old not in text:
                    sys.exit(f"{name} of Luau {plain.name} has no `{old.strip()}` any more: tools/heap.py needs a look")
                text = text.replace(old, new, 1)
            (folder / name).write_text(text)
        print("building a Luau that writes down its heap", file=sys.stderr)
        cores = str(max(1, (os.cpu_count() or 2) - 1))
        with open(folder / "build.log", "w") as log:
            for step in (
                ["cmake", "-S", str(folder), "-B", str(folder / "build"), "-DCMAKE_BUILD_TYPE=Release", "-DLUAU_BUILD_TESTS=OFF",
                 "-DCMAKE_CXX_FLAGS=-ffp-contract=off", "-DLUAU_EXTERN_C=ON",
                 f"-DCMAKE_CXX_STANDARD_LIBRARIES={folder / 'rivet/libstand.a'} -lpthread -ldl -lm"],
                ["cmake", "--build", str(folder / "build"), "--target", "Luau.Repl.CLI", "-j", cores],
            ):
                if subprocess.run(step, stdout=log, stderr=log).returncode != 0:
                    sys.exit(f"it did not build: {folder / 'build.log'}")
    return program


class Heap:
    """One look: every object, and the first way that leads to it."""

    def __init__(self, path: pathlib.Path):
        self.things: dict = {}
        self.roots: dict = {}
        with open(path, errors="replace") as file:
            for line in file:
                if line.startswith('"0x') and '"type"' in line[:40]:
                    name, _, rest = line.partition(":")
                    thing = json.loads(rest.rstrip().rstrip(","))
                    if thing["type"] == "string":
                        thing["data"] = thing.get("data", "")[:40]
                    self.things[name.strip('"')] = thing
                elif line.startswith('"mainthread"'):
                    self.roots.update(re.findall(r'"(\w+)":"(0x\w+)"', line))
        weak = {i for i, o in self.things.items() if o["type"] == "string" and o["data"] == "__mode"}
        self.modes = {}
        for i, o in self.things.items():
            if o["type"] == "table":
                for key, value in self.pairs(o):
                    if key in weak and value:
                        self.modes[i] = self.things[value]["data"]
        self.walk()

    @staticmethod
    def pairs(table: dict):
        flat = table.get("pairs") or []
        return zip(flat[::2], flat[1::2])

    def name(self, key) -> str:
        """A key of a table: a field by its name, anything else as a place in it."""
        thing = self.things.get(key) if key else None
        data = thing["data"] if thing and thing["type"] == "string" else ""
        return data if re.fullmatch(r"[A-Za-z_]\w*", data) else "#"

    def held(self, thing: dict):
        """What a thing holds on to, each with the word for it."""
        kind = thing["type"]
        if kind == "table":
            mode = self.modes.get(thing.get("metatable"), "")
            if thing.get("metatable"):
                yield thing["metatable"], ""
            for key, value in self.pairs(thing):
                if key and "k" not in mode:
                    yield key, "(key)"
                if value and "v" not in mode:
                    yield value, self.name(key)
            if "v" not in mode:
                for value in thing.get("array") or []:
                    if value:
                        yield value, "#"
        elif kind == "function":
            for value, word in itertools.zip_longest(thing.get("upvalues") or [], thing.get("upnames") or [], fillvalue=""):
                yield value, "^" + word
            if thing.get("proto"):
                yield thing["proto"], "code"
        elif kind == "thread":
            for value, word in zip(thing.get("stack") or [], thing.get("stacknames") or []):
                yield value, "" if not word else "fn " + word.split(":")[-1] if word.startswith("frame:") else word
        elif kind == "proto":
            for value in (thing.get("constants") or []) + (thing.get("protos") or []):
                yield value, ""
        for key in ("object", "metatable"):
            if kind not in ("table",) and thing.get(key):
                yield thing[key], ""

    def walk(self) -> None:
        self.up: dict = {}
        self.way: dict = {}
        self.size: collections.Counter = collections.Counter()
        self.count: collections.Counter = collections.Counter()
        order = collections.deque()
        for word, i in self.roots.items():
            if i in self.things:
                self.up[i], self.way[i] = None, ()
                order.append(i)
        # The test server's list of every Instance comes last, so that what a game holds counts for the game.
        later: list = []
        last = False
        while order or later:
            if not order:
                last = True
                for i in later:
                    self.way[i] = ("REC",)
                order.extend(later)
                later = []
            i = order.popleft()
            way, thing = self.way[i], self.things[i]
            told = " ".join(way)
            self.size[told] += thing.get("size", 0)
            self.count[told] += 1
            for value, word in self.held(thing):
                if value not in self.things or value in self.up:
                    continue
                self.up[value] = (i, word)
                self.way[value] = way + (word,) if word and len(way) < DEPTH else way
                if not last and word in ("^rec", "rec"):
                    later.append(value)
                else:
                    order.append(value)

    def keepers(self, name: str) -> collections.Counter:
        """The ways to every destroyed Instance of a name, by how many each keeps."""
        ways: collections.Counter = collections.Counter()
        names = {i for i, o in self.things.items() if o["type"] == "string" and o["data"] == name}
        fields = {i: o["data"] for i, o in self.things.items() if o["type"] == "string" and o["data"] in ("props", "Name", "parent", "kids")}
        for i, thing in self.things.items():
            if thing["type"] != "table":
                continue
            for key, record in self.pairs(thing):
                if not (key and record and self.things[key]["type"] == "userdata" and self.things[record]["type"] == "table"):
                    continue
                has = {fields[k]: v for k, v in self.pairs(self.things[record]) if k in fields}
                props = self.things.get(has.get("props"))
                if "kids" not in has or "parent" in has or not props:
                    continue
                if any(k in fields and fields[k] == "Name" and v in names for k, v in self.pairs(props)):
                    way, at = [], key
                    while at in self.up and self.up[at]:
                        at, word = self.up[at]
                        if word:
                            way.append(word)
                    ways[" ".join(reversed(way))] += 1
        return ways


def main() -> None:
    asks = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    asks.add_argument("game")
    asks.add_argument("--at", default="3,12", help="the minutes of play at which it looks")
    asks.add_argument("--players", default="3")
    asks.add_argument("--of", help="say what keeps the destroyed Instances of this name")
    asks.add_argument("--lines", type=int, default=30)
    asks.add_argument("--looks", help="a folder with looks that were taken before (`--keep`)")
    asks.add_argument("--keep", help="keep the looks in this folder")
    asks = asks.parse_args()
    minutes = [int(m) for m in asks.at.split(",")]
    folder = pathlib.Path(asks.looks or asks.keep or tempfile.mkdtemp(prefix="rivet-heap-")).resolve()
    if not asks.looks:
        folder.mkdir(parents=True, exist_ok=True)
        rivet = ROOT / "compiler/target/release/rivet"
        done = subprocess.run(
            [str(rivet), "test", "--random", "--minutes", str(max(minutes) + 1), "--players", asks.players, "--ping", "200",
             "--loss", "5", "-O0", str(pathlib.Path(asks.game).resolve())],
            env={**os.environ, "RIVET_LUAU": str(luau()), "RIVET_HEAP": str(folder), "RIVET_HEAP_AT": asks.at},
            cwd=ROOT, capture_output=True, text=True,
        )
        if not (folder / f"{minutes[0]}.json").exists():
            sys.exit(done.stdout[-2000:] + done.stderr[-2000:])
    try:
        looks = [Heap(folder / f"{m}.json") for m in minutes if (folder / f"{m}.json").exists()]
    finally:
        if not asks.looks and not asks.keep:
            shutil.rmtree(folder)
    if asks.of:
        for way, count in looks[-1].keepers(asks.of).most_common(asks.lines):
            print(f"{count} kept by {way[-400:] or 'nothing: they go with the next round'}")
        return
    first, then = looks[0], looks[-1]
    said = [f"minute {m}: {sum(look.size.values()) / 1048576:.1f} MB" for m, look in zip(minutes, looks)]
    print(", ".join(said))
    if len(looks) > 1:
        print(f"what grew most, in KB, from minute {minutes[0]} to {minutes[-1]}:")
        grew = {way: then.size[way] - first.size[way] for way in then.size}
        for way in sorted(grew, key=lambda w: -grew[w])[: asks.lines]:
            print(f"{grew[way] // 1024:+8}  {first.size[way] // 1024} to {then.size[way] // 1024}, "
                  f"{first.count[way]} to {then.count[way]} things: {way[-250:]}")
    print(f"what holds most at minute {minutes[-1]}, in KB:")
    for way, size in then.size.most_common(asks.lines):
        print(f"{size // 1024:8}  {then.count[way]} things: {way[-250:]}")


if __name__ == "__main__":
    main()
