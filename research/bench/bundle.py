#!/usr/bin/env python3
"""Puts libraries and a benchmark into one Luau file, so the same file runs off Roblox and on Roblox.

    python3 research/bench/bundle.py [--roblox] [--instances] [--record] [--keep=FILE] [--only=NAMES] [--small] [--keep-mount=Name] [--game=Name,...] out.luau bench.luau Name=path ...

Each Name=path is mounted under one folder, `Packages`, the way Rojo lays a folder out: a file
`x.luau` is a ModuleScript named x, a folder with `init.luau` is a ModuleScript with the rest as
its children, any other folder is a Folder. Every module's code becomes a function that is given
its own `script` and `require`, so `require(script.Parent.Signal)`, `script:FindFirstChild("x")`,
`require("./x")`, `require("@self/x")`, `require("../x")` and `require("@alias/x")` (by the nearest .luaurc's
aliases) find the module inside the bundle.
The benchmark sees the folder as `Packages` and calls `require(Packages.Name)`. A Name with
slashes nests folders: `node_modules/@rbxts/trash=...` lays out an npm package the way roblox-ts
finds it, beside `rbxts_include` (roblox-ts's RuntimeLib and Promise, from the roblox-ts package).
A mount inside another mount replaces the child of that name: `Combo/Actions=game/actions.luau`
is the game's own copy of a file the library asks its users to edit.

Off Roblox the file starts with stand-in.luau (task, Instance, game and friends, written for these
benchmarks only); on Roblox the same file runs as it is, since stand-in.luau steps aside when
`game` exists. `--roblox` leaves out what the stand-in does off Roblox only, its `if __standin
then` blocks: a file meant for Roblox should be built with it. Luau compiles a call to `type`,
`typeof`, `Vector3.new` and the other built-in functions as a fast call only when the file
assigns nothing to that name anywhere, and the stand-in assigns to them, so with the stand-in in
it every such call in the file costs several times more, on Roblox too. A benchmark whose first line is `--!stand-in x.luau` gets that file after
stand-in.luau, for a benchmark that needs more of Roblox off Roblox. Nothing is changed in a library's code but `export type`, which Luau allows only at
a module's top level and so becomes `type` inside the function.

Roblox runs a script of at most 1,048,576 bytes. For a benchmark of many libraries, run it once
per library: `--record` prints `bundle-load N` the first time module N loads; `--keep=FILE` keeps
only the modules FILE lists (one `bundle-load N` per line, the record's output) and the folders
above them; `--only=NAMES` sets the global `__only` before the benchmark, which picks the
libraries it runs; `--small` takes comments, blank lines and indentation out of everything but
the Luau Anvil writes, whose stops count its lines;
`--keep-mount=Name` keeps every module of that mount too, for a library that reaches past what it
loaded off Roblox. `__bundle.reset()` forgets every loaded module, for a benchmark that starts a
library afresh many times; `__bundle.preload(module, value)` gives a module a value without
running it. `--values` makes a .txt file a StringValue holding its text, as Rojo
does, for a library that reads one; a bundle's folder also keeps attributes set on it.
`--instances` makes the tree real Instances on Roblox, Folders and ModuleScripts that the bundle
runs itself, for a library that parents its own Instances to its script or asks `type` of one.
`--game=Name,...` sends the `game:GetService(...)` calls of those mounts' modules to the global
`__bench_game`: a bench's stand-in of Roblox's services for libraries that need one (frames.luau,
for libraries that step on the physics step a Luau execution task never fires), while `game`
itself, and every other module, stays Roblox's own. Only those calls change in their code.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
EXTS = (".luau", ".lua")
SKIP = re.compile(r"(\.spec|\.test|\.story|\.bench|\.server|\.client)\.(luau|lua)$|^(__tests__|tests?|spec|specs|benchmarks?|examples?|docs|node_modules|\.git)$", re.I)


class Node:
    def __init__(self, name, kind, source=None, path=None):
        self.name, self.kind, self.source, self.path = name, kind, source, path
        self.children = []


def module_name(filename):
    for ext in EXTS:
        if filename.endswith(ext):
            return filename[: -len(ext)]
    return None


def read(path):
    text = open(path, encoding="utf-8").read()
    text = re.sub(r"(?m)^(\s*)export\s+type\s", r"\1type ", text)
    return text


VALUES = False  # --values: a .txt file is a StringValue, as Rojo makes it
ROBLOX = False  # --roblox: the stand-in's off-Roblox blocks left out
INSTANCES = False  # --instances: on Roblox the tree is real Instances


def roblox_only(source):
    """The stand-in without its top-level `if __standin then` blocks; an `else` part stays, in `do`."""
    out, skipping = [], None
    for line in source.split("\n"):
        if skipping is None and re.match(r"if __standin then\b", line):
            skipping = "then"
            continue
        if skipping == "then":
            if line == "else":
                skipping = "else"
                out.append("do")
            elif line == "end":
                skipping = None
            continue
        if skipping == "else" and line == "end":
            skipping = None
        out.append(line)
    return "\n".join(out)


def load(path, name):
    if os.path.isfile(path):
        return Node(name, "module", read(path), path)
    init = next((os.path.join(path, "init" + e) for e in EXTS if os.path.exists(os.path.join(path, "init" + e))), None)
    node = Node(name, "module" if init else "folder", read(init) if init else None, init)
    if not init:
        node.path = path
    for entry in sorted(os.listdir(path)):
        full = os.path.join(path, entry)
        if SKIP.search(entry) or entry.startswith("init."):
            continue
        if os.path.isdir(full):
            child = load(full, entry)
            if child.kind == "module" or child.children:
                node.children.append(child)
        elif module_name(entry) is not None:
            node.children.append(Node(module_name(entry), "module", read(full), full))
        elif VALUES and entry.endswith(".txt"):
            value = Node(entry[: -len(".txt")], "value", None, full)
            value.value = open(full, encoding="utf-8").read()
            node.children.append(value)
    return node


def luaurc_aliases(directory):
    """The aliases of the nearest .luaurc above a directory, as absolute paths."""
    d = os.path.abspath(directory)
    while True:
        rc = os.path.join(d, ".luaurc")
        if os.path.isfile(rc):
            try:
                text = re.sub(r"//[^\n]*", "", open(rc, encoding="utf-8").read())
                text = re.sub(r",\s*([}\]])", r"\1", text)
                aliases = json.loads(text).get("aliases", {})
            except ValueError:
                aliases = {}
            if aliases:
                return {k.lower(): os.path.normpath(os.path.join(d, v)) for k, v in aliases.items()}
        parent = os.path.dirname(d)
        if parent == d:
            return {}
        d = parent


def strip(source):
    """Luau with its comments, blank lines and indentation taken out, for a bundle that must fit
    Roblox's script limit. Strings are kept as written; a comment inside a line becomes a space."""
    out, n = [], len(source)
    fresh = [True]  # at the start of a line, where spaces are dropped

    def put(text):
        out.append(text)
        fresh[0] = False

    def newline():
        if out and not fresh[0]:
            out.append("\n")
        fresh[0] = True

    def long_end(j):
        # at "[" of a long bracket: the index past its close, or None when it is not one
        m = re.match(r"\[(=*)\[", source[j:])
        if not m:
            return None
        close = "]" + m.group(1) + "]"
        k = source.find(close, j + len(m.group(0)))
        return n if k < 0 else k + len(close)

    def quoted(j, q):
        # at the quote: the index past the string's end
        j += 1
        while j < n and source[j] != q:
            if source[j] == "\\":
                j += 1
            j += 1
        return j + 1

    def code(j, stop):
        # copies code from j until `stop` ("}" closing an interpolation, or None for the end)
        depth = 0
        while j < n:
            c = source[j]
            if stop and c == "}" and depth == 0:
                return j
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
            if c == "\n":
                newline()
                j += 1
            elif c in " \t\r" and fresh[0]:
                j += 1
            elif c == "-" and source.startswith("--", j):
                end = long_end(j + 2) if source.startswith("[", j + 2) else None
                if end is None:
                    k = source.find("\n", j)
                    j = n if k < 0 else k
                elif "\n" in source[j:end]:
                    newline()
                    j = end
                else:
                    put(" ")
                    j = end
            elif c in "\"'":
                k = quoted(j, c)
                put(source[j:k])
                j = k
            elif c == "[" and long_end(j) is not None:
                k = long_end(j)
                put(source[j:k])
                j = k
            elif c == "`":
                put("`")
                j += 1
                while j < n and source[j] != "`":
                    if source[j] == "\\":
                        put(source[j : j + 2])
                        j += 2
                    elif source[j] == "{":
                        put("{")
                        j = code(j + 1, "}")
                        put("}")
                        j += 1
                    else:
                        put(source[j])
                        j += 1
                put("`")
                j += 1
            else:
                put(c)
                j += 1
        return j

    code(0, None)
    return "".join(out)


def fs_key(node):
    """The path a require names a node by: a file without its extension, or a folder."""
    if node.kind == "module" and node.path and os.path.basename(node.path).startswith("init."):
        return os.path.normpath(os.path.dirname(node.path))
    if node.path:
        return os.path.normpath(os.path.splitext(node.path)[0])
    return None


GAME = set()  # --game: mounts whose modules see `__bench_game` as `game`


def bundle(bench, mounts, record=False, keep=None, only=None, small=False):
    root = Node("Packages", "folder")
    for name, path in mounts:
        *folders, name = name.split("/")
        parent = root
        for f in folders:
            found = next((c for c in parent.children if c.name == f), None)
            if not found:
                found = Node(f, "folder")
                parent.children.append(found)
            parent = found
        # A mount over a module's own child replaces it: a library set up by editing its own file.
        parent.children = [c for c in parent.children if c.name != name]
        parent.children.append(load(path, name))
    nodes = []

    def number(node, parent):
        node.index = len(nodes) + 1
        node.parent = parent
        nodes.append(node)
        for child in node.children:
            number(child, node.index)

    number(root, 0)
    if isinstance(keep, tuple):
        _, files, roots = keep
        keep = set(files) | {
            n.index for n in nodes if n.path and any(n.path == r or n.path.startswith(r + os.sep) for r in roots)
        }
    by_fs = {fs_key(n): n.index for n in nodes if fs_key(n)}
    alias_of = {}
    for n in nodes:
        if n.kind != "module":
            continue
        found = {}
        for target in set(re.findall(r"""require\(\s*["'](@[A-Za-z0-9_-]+(?:/[^"']*)?)["']\s*\)""", n.source)):
            name, _, rest = target[1:].partition("/")
            if name.lower() == "self":
                continue
            base = luaurc_aliases(os.path.dirname(n.path)).get(name.lower())
            if base is None:
                continue
            full = os.path.normpath(os.path.join(base, rest)) if rest else base
            full = re.sub(r"\.luau?$", "", full)
            if full in by_fs:
                found[target] = by_fs[full]
        if found:
            alias_of[n.index] = found
    shrink = strip if small else (lambda source: source)
    stand = (lambda source: shrink(roblox_only(source))) if ROBLOX else shrink
    out = [stand(open(os.path.join(HERE, "stand-in.luau"), encoding="utf-8").read()), ""]
    # Roblox's own Instance, before a stand-in of the bench's own shadows it, for --instances.
    out.append("local __bundle_Instance = Instance")
    first = open(bench, encoding="utf-8").readline()
    if first.startswith("--!stand-in "):
        for extra in first.split()[1:]:
            out += [stand(open(os.path.join(HERE, extra), encoding="utf-8").read()), ""]
    out.append("local __bundle = {}")
    out.append("do")
    out.append("local nodes, fns, values, loading, aliases, byInstance = {}, {}, {}, {}, {}, {}")
    out.append("local Node = {}")
    out.append("local function req(from, target)")
    out.append("  if type(target) == 'string' and aliases[from] and aliases[from][target] then target = nodes[aliases[from][target]].object end")
    out.append("  if type(target) == 'string' then")
    out.append("    local function walk(here, path)")
    out.append("      for part in string.gmatch(path, '[^/]+') do")
    out.append("        if part == '..' then here = nodes[here].parent")
    out.append("        elseif part ~= '.' then")
    out.append("          here = nodes[here].children[(string.gsub(part, '%.luau?$', ''))]")
    out.append("          if not here then return nil end")
    out.append("        end")
    out.append("      end")
    out.append("      return here")
    out.append("    end")
    out.append("    -- Luau's rule: ./ and ../ start from the module's folder, even from an init file, whose")
    out.append("    -- own children are @self/. Libraries written before that rule changed counted from an init")
    out.append("    -- file's own folder: tried second, when the first finds nothing.")
    out.append("    local here, older")
    out.append("    if string.sub(target, 1, 6) == '@self/' then here = walk(from, string.sub(target, 7))")
    out.append("    elseif string.sub(target, 1, 2) == './' then")
    out.append("      here = walk(nodes[from].parent, string.sub(target, 3))")
    out.append("      older = nodes[from].init and walk(from, string.sub(target, 3))")
    out.append("    elseif string.sub(target, 1, 3) == '../' then")
    out.append("      here = walk(nodes[nodes[from].parent].parent, string.sub(target, 4))")
    out.append("      older = nodes[from].init and walk(nodes[from].parent, string.sub(target, 4))")
    out.append("    else error('bundle: cannot require ' .. target, 2) end")
    out.append("    -- A module never requires itself: there the older rule was meant.")
    out.append("    if here == from and older then here = older end")
    out.append("    here = here or older")
    out.append("    if not here then error('bundle: no module ' .. target .. ' from ' .. nodes[from].name, 2) end")
    out.append("    target = nodes[here].object")
    out.append("  end")
    out.append("  local i = if getmetatable(target) == Node then rawget(target, '__index_of') else byInstance[target]")
    out.append("  if not i or not fns[i] then error('bundle: require of something that is not a module', 2) end")
    out.append("  if loading[i] ~= 'done' then")
    out.append("    if loading[i] then error('bundle: circular require of ' .. nodes[i].name, 2) end")
    out.append("    loading[i] = true")
    if record:
        out.append("    print('bundle-load ' .. i)")
    out.append("    local r = table.pack(fns[i](nodes[i].object, function(t) return req(i, t) end))")
    out.append("    if r.n ~= 1 then error('bundle: module ' .. nodes[i].name .. ' did not return exactly one value', 2) end")
    out.append("    values[i] = r[1]")
    out.append("    loading[i] = 'done'")
    out.append("  end")
    out.append("  return values[i]")
    out.append("end")
    # a module in the bundle is never moved or destroyed: these signals never fire
    out.append("local NodeSignal = { Connect = function() return { Connected = true, Disconnect = function(c) c.Connected = false end } end }")
    out.append("NodeSignal.Once = NodeSignal.Connect")
    out.append("Node.__index = function(self, key)")
    out.append("  local n = nodes[rawget(self, '__index_of')]")
    out.append("  if key == 'Name' then return n.name end")
    out.append("  if key == 'Parent' then return n.parent ~= 0 and nodes[n.parent].object or nil end")
    out.append("  if key == 'ClassName' then return n.module and 'ModuleScript' or n.value and 'StringValue' or 'Folder' end")
    out.append("  if key == 'Value' and n.value then return n.value end")
    out.append("  if key == 'GetAttribute' then return function(_, a) return n.attrs and n.attrs[a] end end")
    out.append("  if key == 'SetAttribute' then return function(_, a, v) n.attrs = n.attrs or {}; n.attrs[a] = v end end")
    out.append("  if key == 'FindFirstChild' or key == 'WaitForChild' then return function(_, name) local c = n.children[name]; return c and nodes[c].object end end")
    out.append("  if key == 'GetChildren' then return function() local t = {}; for _, c in n.order do table.insert(t, nodes[c].object) end; return t end end")
    out.append("  if key == 'GetDescendants' then return function() local t = {}; local function walk(m) for _, c in nodes[m].order do table.insert(t, nodes[c].object); walk(c) end end; walk(n.index); return t end end")
    out.append("  if key == 'IsA' then return function(_, c) return c == (n.module and 'ModuleScript' or n.value and 'StringValue' or 'Folder') or c == 'Instance' or (n.module and (c == 'LuaSourceContainer' or c == 'ModuleScript')) or (n.value and c == 'ValueBase') end end")
    out.append("  if key == 'FindFirstAncestor' then return function(_, name) local p = n.parent; while p ~= 0 do if nodes[p].name == name then return nodes[p].object end; p = nodes[p].parent end; return nil end end")
    out.append("  if key == 'FindFirstAncestorOfClass' or key == 'FindFirstAncestorWhichIsA' then return function(_, c) local p = n.parent; while p ~= 0 do if nodes[p].object:IsA(c) then return nodes[p].object end; p = nodes[p].parent end; return nil end end")
    out.append("  if key == 'AncestryChanged' or key == 'Destroying' then return NodeSignal end")
    out.append("  if key == 'GetActor' then return function() return nil end end")
    out.append("  if key == 'IsDescendantOf' then return function(_, other) local p = n.parent; while p ~= 0 do if nodes[p].object == other then return true end; p = nodes[p].parent end; return false end end")
    out.append("  if key == 'GetFullName' then return function() local s = n.name; local p = n.parent; while p ~= 0 do s = nodes[p].name .. '.' .. s; p = nodes[p].parent end; return s end end")
    out.append("  local c = n.children[key]")
    out.append("  if c then return nodes[c].object end")
    out.append("  error(tostring(key) .. ' is not a valid member of ' .. n.name, 2)")
    out.append("end")
    out.append("Node.__tostring = function(self) return nodes[rawget(self, '__index_of')].name end")
    out.append("Node.__type = 'Instance'")
    if keep is not None:
        # the tree holds the kept modules and the folders above them
        held = set()
        for n in nodes:
            if n.index in keep:
                i = n.index
                while i and i not in held:
                    held.add(i)
                    i = nodes[i - 1].parent
        held.add(1)
    for n in nodes:
        if keep is not None and n.index not in held:
            continue
        kids = [c for c in n.children if keep is None or c.index in held]
        children = ", ".join(f"[{c.name!r}] = {c.index}".replace("'", '"') for c in kids)
        order = ", ".join(str(c.index) for c in kids)
        out.append(f"nodes[{n.index}] = {{ index = {n.index}, name = {n.name!r}, parent = {n.parent}, module = {'true' if n.kind == 'module' else 'false'}, init = {'true' if n.kind == 'module' and n.path and os.path.basename(n.path).startswith('init.') else 'false'}, children = {{ {children} }}, order = {{ {order} }} }}".replace("'", '"'))
        if n.kind == "value":
            out.append(f"nodes[{n.index}].value = {json.dumps(n.value)}")
        out.append(f"nodes[{n.index}].object = setmetatable({{ __index_of = {n.index} }}, Node)")
    for i, found in alias_of.items():
        if keep is not None:
            found = {k: v for k, v in found.items() if v in held}
            if i not in held or not found:
                continue
        out.append(f"aliases[{i}] = {{ " + ", ".join(f'["{k}"] = {v}' for k, v in found.items()) + " }")
    for n in nodes:
        if n.kind != "module" or (keep is not None and n.index not in keep):
            continue
        rel = os.path.relpath(n.path, os.path.dirname(n.path))
        out.append(f"fns[{n.index}] = function(script, require, ...) -- {rel}")
        here = os.path.normpath(n.path)
        source = n.source
        if any(name in GAME and (here == os.path.normpath(path) or here.startswith(os.path.normpath(path) + os.sep)) for name, path in mounts):
            source = re.sub(r"\bgame:(GetService|FindService)\(", r"__bench_game:\1(", source)
        # Anvil's Luau names its Anvil lines by counting its own lines, so it is never shrunk.
        anvil = "-- Written by Anvil from " in n.source[:400]
        out.append(source if anvil else shrink(source))
        out.append("end")
    if INSTANCES:
        out.append("-- --instances: on Roblox the tree is real Instances, the ModuleScripts empty, run by the bundle.")
        out.append("if not __standin then")
        out.append("  for i, n in nodes do")
        out.append("    local inst = __bundle_Instance.new(if n.module then 'ModuleScript' elseif n.value then 'StringValue' else 'Folder')")
        out.append("    inst.Name = n.name")
        out.append("    if n.value then inst.Value = n.value end")
        out.append("    n.object = inst")
        out.append("    byInstance[inst] = i")
        out.append("  end")
        out.append("  for _, n in nodes do")
        out.append("    if n.parent ~= 0 then n.object.Parent = nodes[n.parent].object end")
        out.append("  end")
        out.append("end")
    out.append("__bundle.Packages = nodes[1].object")
    out.append("-- Forgets every loaded module, so the next require runs it again, as a new server would.")
    out.append("__bundle.reset = function() table.clear(values); table.clear(loading) end")
    out.append("__bundle.require = function(t) return req(1, t) end")
    out.append("-- Gives a module a value without running it, for a bench that swaps one part of a library.")
    out.append("__bundle.preload = function(t, v) local i = if getmetatable(t) == Node then rawget(t, '__index_of') else byInstance[t]; values[i] = v; loading[i] = 'done' end")
    out.append("end")
    if only is not None:
        out.append(f"__only = {json.dumps(only)}")
    out.append("local Packages = __bundle.Packages")
    out.append("local require = __bundle.require")
    out.append(shrink(open(bench, encoding="utf-8").read()))
    return "\n".join(out) + "\n"


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    args = sys.argv[1:]
    record, keep, only, small, keep_mounts = False, None, None, False, set()
    while args and args[0].startswith("--"):
        flag, _, value = args.pop(0).partition("=")
        if flag == "--record":
            record = True
        elif flag == "--keep":
            keep = {int(line.split()[1]) for line in open(value) if line.startswith("bundle-load ")}
        elif flag == "--only":
            only = value
        elif flag == "--small":
            small = True
        elif flag == "--keep-mount":
            keep_mounts.add(value)
        elif flag == "--values":
            global VALUES
            VALUES = True
        elif flag == "--instances":
            global INSTANCES
            INSTANCES = True
        elif flag == "--roblox":
            global ROBLOX
            ROBLOX = True
        elif flag == "--game":
            GAME.update(value.split(","))
        else:
            sys.exit(f"bundle.py: no option {flag}")
    out, bench, *specs = args
    mounts = []
    for spec in specs:
        name, _, path = spec.partition("=")
        mounts.append((name, path))
    if keep is not None and keep_mounts:
        keep = ("files", keep, {os.path.normpath(p) for n, p in mounts if n in keep_mounts})
    open(out, "w", encoding="utf-8").write(bundle(bench, mounts, record, keep, only, small))


if __name__ == "__main__":
    main()
