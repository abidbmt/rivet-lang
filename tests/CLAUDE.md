# The tests

Each folder's `README.md` says what it holds and how to run it. `python3 tools/lists.py tests` prints the first lines of them all. A new folder brings its own, so two pull requests that each add one never meet. <!-- list -->

`stand-in.luau` is what cases that need Roblox run on: a clock, `task`, Instances to destroy.

**A new check is tried on a fault first:** plant one, see it found, and keep it planted (`tests/standin/planted.py` does it for the comparing with Roblox). Until 2026-12-31 nobody had, and nine faults went by.
