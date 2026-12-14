#!/usr/bin/env python3
"""Writes the archives tests/units.rs reads, with Python's zipfile, so Rivet's
reader is checked against a ZIP writer other than its own. BLAKE3 comes from
the `blake3` package (pip install blake3); SHA-256 from hashlib.

    python3 compiler/tests/archive/make.py
"""
import hashlib
import io
import json
import os
import zipfile

import blake3

HERE = os.path.dirname(os.path.abspath(__file__))


def b3(data):
    return blake3.blake3(data).hexdigest()[:32]


def sha(data):
    return hashlib.sha256(data).hexdigest()


class Unseekable(io.RawIOBase):
    def __init__(self, buf):
        self.buf = buf

    def writable(self):
        return True

    def write(self, b):
        return self.buf.write(b)

    def tell(self):
        return self.buf.tell()

    def flush(self):
        pass


def archive(name, header, package, content, objects, extra=(), method=zipfile.ZIP_STORED,
            stream=False):
    lines = [header, package] + content
    manifest = "".join(json.dumps(r, separators=(",", ":")) + "\n" for r in lines)
    buf = io.BytesIO()
    # A stream that cannot seek makes zipfile write each entry's sizes after
    # its bytes, in a data descriptor, as Studio does (flag bit 3).
    out = Unseekable(buf) if stream else buf
    with zipfile.ZipFile(out, "w", method) as z:
        def put(path, data):
            info = zipfile.ZipInfo(path, (1980, 1, 1, 0, 0, 0))
            info.compress_type = method
            z.writestr(info, data)
        put("manifest.jsonl", manifest.encode())
        for digest, data in objects:
            put("objects/" + digest, data)
        for path, data in extra:
            put(path, data)
    with open(os.path.join(HERE, name), "wb") as f:
        f.write(buf.getvalue())


place = b"<roblox!old place"
script = b"print('kept')"
asset = b"an asset's bytes"
header = {"kind": "header", "version": 1, "digestAlgorithm": "blake3-128"}
package = {"kind": "package", "type": "place", "place": "Place.rbxl"}
archive(
    "kept.rbx", header, package,
    [
        {"kind": "content", "path": "Place.rbxl", "objectDigest": b3(place)},
        {"kind": "content", "path": "Scripts/Main.luau", "objectDigest": b3(script)},
        {"kind": "content", "path": "Models/Tree", "asset": {"id": 1818, "version": 3}},
        {"kind": "content", "asset": {"id": 2020, "version": 1}, "objectDigest": b3(asset)},
    ],
    [(b3(place), place), (b3(script), script), (b3(asset), asset)],
    extra=[("notes/readme.txt", b"kept as it is")],
    stream=True,
)

sha_header = {"kind": "header", "version": 1, "digestAlgorithm": "sha-256"}
one = [{"kind": "content", "path": "Place.rbxl", "objectDigest": sha(place)}]
archive("compressed.rbx", sha_header, package, one, [(sha(place), place)], method=zipfile.ZIP_DEFLATED)
archive("wrong-digest.rbx", sha_header, package, one, [(sha(place), place + b"!")])
archive("dot-dot.rbx", sha_header, package,
        one + [{"kind": "content", "path": "Scripts/../x", "objectDigest": sha(place)}],
        [(sha(place), place)])
archive("no-header.rbx", package, sha_header, one, [(sha(place), place)])
archive("model.rbx", sha_header, {"kind": "package", "type": "model"}, one, [(sha(place), place)])
