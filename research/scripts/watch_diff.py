#!/usr/bin/env python3
"""What changed for a game script between two of Roblox's builds, from their full API dumps (pain 67).

    python3 research/scripts/watch_diff.py OLD-Full-API-Dump.json NEW-Full-API-Dump.json

The dumps come from the Roblox-Client-Tracker's branch `roblox`, one commit per build:
    git -C tracker.git show <commit>:Full-API-Dump.json > full-0.751.json

A member a game script can use is one whose security is None (a property's read security) and which
is not NotScriptable; the same rule as tools/roblox-api.py, without its Studio plugins. Lists members
added, gone, and changed (type, parameters, tags, security), then Roblox's three-phase switches
(properties of type Enum.RolloutState) in the new build, with which a place file can set.
"""
import json
import os
import sys


def security(m):
    s = m.get("Security", "None")
    return s.get("Read", "None") if isinstance(s, dict) else s


def usable(m):
    return security(m) == "None" and "NotScriptable" not in (m.get("Tags") or [])


def shape(m):
    kind = m["MemberType"]
    if kind == "Property":
        t = m["ValueType"]
        return f"{t.get('Category')}:{t['Name']}"
    if kind in ("Function", "Callback"):
        params = ", ".join(f"{p['Name']}: {p['Type']['Name']}" for p in m.get("Parameters", []))
        ret = m.get("ReturnType", {})
        ret = ret.get("Name") if isinstance(ret, dict) else ",".join(r["Name"] for r in ret)
        return f"({params}) -> {ret}"
    if kind == "Event":
        return "(" + ", ".join(f"{p['Name']}: {p['Type']['Name']}" for p in m.get("Parameters", [])) + ")"
    return kind


def members(dump):
    out = {}
    for c in dump["Classes"]:
        for m in c["Members"]:
            if usable(m):
                tags = sorted(t for t in (m.get("Tags") or []) if isinstance(t, str))
                out[f"{c['Name']}.{m['Name']}"] = (m["MemberType"], shape(m), tags)
    for e in dump["Enums"]:
        for item in e["Items"]:
            out[f"Enum.{e['Name']}.{item['Name']}"] = ("EnumItem", str(item.get("Value")), [])
    return out


def main():
    old_dump, new_dump = (json.load(open(p, encoding="utf-8")) for p in sys.argv[1:3])
    old, new = members(old_dump), members(new_dump)
    print(f"{os.path.basename(sys.argv[1])} to {os.path.basename(sys.argv[2])}")
    added = sorted(set(new) - set(old))
    gone = sorted(set(old) - set(new))
    changed = sorted(k for k in set(old) & set(new) if old[k] != new[k])
    print(f"added {len(added)}, gone {len(gone)}, changed {len(changed)}")
    for k in added:
        print(f"+ {k} {new[k][0]} {new[k][1]} {' '.join(new[k][2])}".rstrip())
    for k in gone:
        print(f"- {k} {old[k][0]} {old[k][1]} {' '.join(old[k][2])}".rstrip())
    for k in changed:
        print(f"~ {k}: {old[k][1]} {' '.join(old[k][2])} -> {new[k][1]} {' '.join(new[k][2])}")
    print()
    print("Three-phase switches (Enum.RolloutState) in the new build:")
    for c in new_dump["Classes"]:
        for m in c["Members"]:
            if m["MemberType"] == "Property" and m["ValueType"]["Name"] == "RolloutState":
                s = m.get("Security", {})
                tags = m.get("Tags") or []
                if "Hidden" in tags or "RobloxSecurity" in (s.get("Read"), s.get("Write")):
                    continue
                who = "a script reads it" if usable(m) else "only the place file holds it"
                print(f"  {c['Name']}.{m['Name']}: {who}")


if __name__ == "__main__":
    main()
