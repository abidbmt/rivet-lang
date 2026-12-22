#!/usr/bin/env python3
"""Download the test place, as the owner last saved it, to use as the template
of every place Anvil builds.

    python3 tools/roblox-template.py ~/.cache/anvil/template
    cargo run --manifest-path compiler/Cargo.toml -- place examples/wave-defense --template ~/.cache/anvil/template

The file is named by what Roblox sends: template.rbxl for a place file, and
template.rbx for a Roblox Archive, which Roblox sends from mid-January 2027
(devforum.roblox.com/t/5027517). `anvil place --template` reads either, and
given the name without an extension finds the one written. The place keeps
every setting saved in it; `anvil place` replaces only Anvil's own folders. A
place saved from Studio with File > Save to File works as a template the same
way, in either format.

Needs the Open Cloud key with legacy-asset:manage, which Roblox's Asset Delivery
API asks for, and the test place's ids as tools/roblox-run.py reads them.

API reference, read 2026-12-14:
https://create.roblox.com/docs/cloud/reference/features/assets
"""
import gzip
import json
import os
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
roblox_run = __import__("roblox-run")
EXTENSIONS = (".rbx", ".rbxl", ".rbxlx")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    _, place = roblox_run.place_ids()
    try:
        answer = roblox_run.request("GET", f"{roblox_run.API}/asset-delivery-api/v1/assetId/{place}")
    except SystemExit as err:
        text = str(err)
        if "Scope not authorized" in text:
            sys.exit(text + "\nAdd legacy-asset:manage to the Open Cloud key, or save the place "
                     "from Studio with File > Save to File and pass that file as the template.")
        raise
    location = answer.get("location")
    if not location:
        sys.exit(f"Roblox gave no download link: {json.dumps(answer)}")
    req = urllib.request.Request(location, headers={"Accept-Encoding": "gzip"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = resp.read()
        if resp.headers.get("Content-Encoding") == "gzip" or data[:2] == b"\x1f\x8b":
            data = gzip.decompress(data)
    if data.startswith(b"PK\x03\x04"):
        ext = ".rbx"
    elif data.startswith(b"<roblox!"):
        ext = ".rbxl"
    elif data.startswith(b"<roblox"):
        ext = ".rbxlx"
    else:
        sys.exit("The download is neither a place file nor a Roblox Archive.")
    base, given = os.path.splitext(os.path.expanduser(sys.argv[1]))
    if given not in EXTENSIONS:
        base += given
    out = base + ext
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, "wb") as f:
        f.write(data)
    # An older download in the other format would be found first by name.
    for other in EXTENSIONS:
        if other != ext and os.path.exists(base + other):
            os.remove(base + other)
    kind = "a Roblox Archive" if ext == ".rbx" else "a place file"
    print(f"saved place {place} as {kind} ({len(data)} bytes) to {out}")


if __name__ == "__main__":
    main()
