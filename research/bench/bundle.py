#!/usr/bin/env python3
"""Puts libraries and a benchmark into one Luau file, so the same file runs off Roblox and on Roblox.

    python3 research/bench/bundle.py out.luau bench.luau Name=path/to/folder-or-file [Name=...]

Each Name=path is mounted under one folder, `Packages`, the way Rojo lays a folder out: a file
`x.luau` is a ModuleScript named x, a folder with `init.luau` is a ModuleScript with the rest as
its children, any other folder is a Folder. Every module's code becomes a function that is given
its own `script` and `require`, so `require(script.Parent.Signal)`, `script:FindFirstChild("x")`,
`require("./x")`, `require("@self/x")`, `require("../x")` and `require("@alias/x")` (by the nearest .luaurc's
aliases) find the module inside the bundle.
The benchmark sees the folder as `Packages` and calls `require(Packages.Name)`. A Name with
slashes nests folders: `node_modules/@rbxts/trash=...` lays out an npm package the way roblox-ts
finds it, beside `rbxts_include` (roblox-ts's RuntimeLib and Promise, from the roblox-ts package).

Off Roblox the file starts with stand-in.luau (task, Instance, game and friends, written for these
benchmarks only); on Roblox the same file runs as it is, since stand-in.luau steps aside when
`game` exists. A benchmark whose first line is `--!stand-in x.luau` gets that file after
stand-in.luau, for a benchmark that needs more of Roblox off Roblox. Nothing is changed in a library's code but `export type`, which Luau allows only at
a module's top level and so becomes `type` inside the function.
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


def fs_key(node):
    """The path a require names a node by: a file without its extension, or a folder."""
    if node.kind == "module" and node.path and os.path.basename(node.path).startswith("init."):
        return os.path.normpath(os.path.dirname(node.path))
    if node.path:
        return os.path.normpath(os.path.splitext(node.path)[0])
    return None


def bundle(bench, mounts):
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
        parent.children.append(load(path, name))
    nodes = []

    def number(node, parent):
        node.index = len(nodes) + 1
        node.parent = parent
        nodes.append(node)
        for child in node.children:
            number(child, node.index)

    number(root, 0)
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
    out = [open(os.path.join(HERE, "stand-in.luau"), encoding="utf-8").read(), ""]
    first = open(bench, encoding="utf-8").readline()
    if first.startswith("--!stand-in "):
        for extra in first.split()[1:]:
            out += [open(os.path.join(HERE, extra), encoding="utf-8").read(), ""]
    out.append("local __bundle = {}")
    out.append("do")
    out.append("local nodes, fns, values, loading, aliases = {}, {}, {}, {}, {}")
    out.append("local Node = {}")
    out.append("local function req(from, target)")
    out.append("  if type(target) == 'string' and aliases[from] and aliases[from][target] then target = nodes[aliases[from][target]].object end")
    out.append("  if type(target) == 'string' then")
    out.append("    local here = from")
    out.append("    local path = target")
    out.append("    if string.sub(path, 1, 6) == '@self/' then path = string.sub(path, 7)")
    out.append("    elseif string.sub(path, 1, 2) == './' then")
    out.append("      -- Luau's rule: ./ is the module's siblings, even from an init file (@self is its children).")
    out.append("      -- Libraries written before that rule changed mean an init file's own children; tried second.")
    out.append("      here = nodes[from].parent; path = string.sub(path, 3)")
    out.append("      local first = string.match(path, '^[^/]+'); first = first and string.gsub(first, '%.luau?$', '')")
    out.append("      if nodes[from].init and first and not nodes[here].children[first] and nodes[from].children[first] then here = from end")
    out.append("    elseif string.sub(path, 1, 3) == '../' then here = nodes[nodes[from].parent].parent; path = string.sub(path, 4)")
    out.append("    else error('bundle: cannot require ' .. target, 2) end")
    out.append("    if nodes[from].index and string.sub(target, 1, 6) ~= '@self/' and false then end")
    out.append("    for part in string.gmatch(path, '[^/]+') do")
    out.append("      if part == '..' then here = nodes[here].parent")
    out.append("      elseif part ~= '.' then")
    out.append("        local name = string.gsub(part, '%.luau?$', '')")
    out.append("        local found = nodes[here].children[name]")
    out.append("        if not found then error('bundle: no module ' .. target .. ' from ' .. nodes[from].name, 2) end")
    out.append("        here = found")
    out.append("      end")
    out.append("    end")
    out.append("    target = nodes[here].object")
    out.append("  end")
    out.append("  local i = rawget(target, '__index_of')")
    out.append("  if not i or not fns[i] then error('bundle: require of something that is not a module', 2) end")
    out.append("  if loading[i] ~= 'done' then")
    out.append("    if loading[i] then error('bundle: circular require of ' .. nodes[i].name, 2) end")
    out.append("    loading[i] = true")
    out.append("    local r = table.pack(fns[i](nodes[i].object, function(t) return req(i, t) end))")
    out.append("    if r.n ~= 1 then error('bundle: module ' .. nodes[i].name .. ' did not return exactly one value', 2) end")
    out.append("    values[i] = r[1]")
    out.append("    loading[i] = 'done'")
    out.append("  end")
    out.append("  return values[i]")
    out.append("end")
    out.append("Node.__index = function(self, key)")
    out.append("  local n = nodes[rawget(self, '__index_of')]")
    out.append("  if key == 'Name' then return n.name end")
    out.append("  if key == 'Parent' then return n.parent ~= 0 and nodes[n.parent].object or nil end")
    out.append("  if key == 'ClassName' then return n.module and 'ModuleScript' or 'Folder' end")
    out.append("  if key == 'FindFirstChild' or key == 'WaitForChild' then return function(_, name) local c = n.children[name]; return c and nodes[c].object end end")
    out.append("  if key == 'GetChildren' then return function() local t = {}; for _, c in n.order do table.insert(t, nodes[c].object) end; return t end end")
    out.append("  if key == 'GetDescendants' then return function() local t = {}; local function walk(m) for _, c in nodes[m].order do table.insert(t, nodes[c].object); walk(c) end end; walk(n.index); return t end end")
    out.append("  if key == 'IsA' then return function(_, c) return c == (n.module and 'ModuleScript' or 'Folder') or c == 'Instance' or (n.module and (c == 'LuaSourceContainer' or c == 'ModuleScript')) end end")
    out.append("  if key == 'FindFirstAncestor' then return function(_, name) local p = n.parent; while p ~= 0 do if nodes[p].name == name then return nodes[p].object end; p = nodes[p].parent end; return nil end end")
    out.append("  if key == 'GetFullName' then return function() local s = n.name; local p = n.parent; while p ~= 0 do s = nodes[p].name .. '.' .. s; p = nodes[p].parent end; return s end end")
    out.append("  local c = n.children[key]")
    out.append("  if c then return nodes[c].object end")
    out.append("  error(tostring(key) .. ' is not a valid member of ' .. n.name, 2)")
    out.append("end")
    out.append("Node.__tostring = function(self) return nodes[rawget(self, '__index_of')].name end")
    out.append("Node.__type = 'Instance'")
    for n in nodes:
        children = ", ".join(f"[{c.name!r}] = {c.index}".replace("'", '"') for c in n.children)
        order = ", ".join(str(c.index) for c in n.children)
        out.append(f"nodes[{n.index}] = {{ index = {n.index}, name = {n.name!r}, parent = {n.parent}, module = {'true' if n.kind == 'module' else 'false'}, init = {'true' if n.kind == 'module' and n.path and os.path.basename(n.path).startswith('init.') else 'false'}, children = {{ {children} }}, order = {{ {order} }} }}".replace("'", '"'))
        out.append(f"nodes[{n.index}].object = setmetatable({{ __index_of = {n.index} }}, Node)")
    for i, found in alias_of.items():
        out.append(f"aliases[{i}] = {{ " + ", ".join(f'["{k}"] = {v}' for k, v in found.items()) + " }")
    for n in nodes:
        if n.kind != "module":
            continue
        rel = os.path.relpath(n.path, os.path.dirname(n.path))
        out.append(f"fns[{n.index}] = function(script, require, ...) -- {rel}")
        out.append(n.source)
        out.append("end")
    out.append("__bundle.Packages = nodes[1].object")
    out.append("__bundle.require = function(t) return req(1, t) end")
    out.append("end")
    out.append("local Packages = __bundle.Packages")
    out.append("local require = __bundle.require")
    out.append(open(bench, encoding="utf-8").read())
    return "\n".join(out) + "\n"


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    out, bench, *specs = sys.argv[1:]
    mounts = []
    for spec in specs:
        name, _, path = spec.partition("=")
        mounts.append((name, path))
    open(out, "w", encoding="utf-8").write(bundle(bench, mounts))


if __name__ == "__main__":
    main()
