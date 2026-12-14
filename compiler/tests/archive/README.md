# Archive cases

Roblox Archives (`.rbx`) that `tests/units.rs` reads, written by `make.py` with Python's `zipfile`, so Rivet's reader (`src/archive.rs`) is checked against a ZIP writer other than its own. `kept.rbx` is laid out as Studio writes an archive: BLAKE3 digests, sizes after each entry's bytes, a script's source as its own object. The rest each break one rule of the spec.

```sh
pip install blake3
python3 compiler/tests/archive/make.py
```
