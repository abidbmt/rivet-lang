# Carried over from the old repository

Copied once on 13 December 2026 from `abidbmt/rivet` at commit `bced0d00`, as plan.md's "What carries over" lists. None of it is a decision about Rivet. The setup step decides where each piece finally lives, and may drop what turns out unused. The old repository stays as it is, as a record; nothing here needs it attached.

| Folder | What it is | Old place |
|---|---|---|
| [platform/](platform/) | The platform log and notes on Luau and Roblox, read up to Luau 0.750 and Roblox release 750, and the weekly watch's steps ([watch.md](platform/watch.md)) | `platform/`, `docs/platform-watch.md` |
| [tools/](tools/) | `platform-age.py` says how old the platform log is; `measure/` is a host built on Luau's VM that measures memory, frames and the collector, with `measure.py` and its old stage drivers as examples | `tools/` |
| [bench/wave-step/](bench/wave-step/) | The 50,000-enemy step: the hand-written Luau bar (`bar.luau`), the bench world (`bench.luau`), the Roblox stand-in it runs on, and the old runs (`bench.out`) | `sketch/stages/1-wave-step/luau/`, `tests/stage1/roblox.luau` |
| [ports/](ports/) | Seven pieces of licensed open-source Roblox code (Chickynoid, decimal, jecs, rbx-cryptography, a simple game, Vesteria's damage manager, Welcome To Hell's activation), each with its original in `original/` with its license, a play harness, a Roblox stand-in and expected output | `tests/ports/` |
| [research/alloy.md](research/alloy.md) | Notes on Alloy, read at 0.1.9. Alloy is at 0.2.1 now: read it again before taking anything from it | `research/alloy.md` |
| [research/real-code/](research/real-code/) | About 550 open-source Roblox repositories from Wally, pesde, Ember and the Roblox OSS Community Discord, with counts for each, and the scripts that collected and counted them. npm's `@rbxts` packages are missing | `research/real-code/` |

## Moved out since

- `tools/build-luau.sh` and `tools/luau-version` moved to the top-level `tools/` on 13 December 2026, when the new compiler's tests started using them.

## Left out on purpose

- Every Rivet file (`.rivet`) and every expected compiler error. They are written in the old Rivet, whose forms do not carry over.
- The old method: CLAUDE.md, `docs/`, `sketch/`, pick notes, pages, the queue, `tried/` tags.
- The old compiler.

## Read with care

- **The old READMEs** in `ports/`, `bench/`, `tools/measure/` and `research/real-code/` describe the old project's Rivet, its answers and its paths. Read them for what the code is and where it came from, not for how Rivet should look.
- **`bench/wave-step/bar.luau`** is careful hand-written Luau with the old Rivet's meaning, such as when a step stops. It is a starting point for game 2's bar, not the bar itself.
- **Besides `original/`,** a port's `.luau` files are the old harness, and some, such as `rbx-cryptography/sha256.luau`, are Luau the old compiler wrote. The originals and their expected output are what matter.
- **Paths** in scripts point at the old layout and need fixing before they run.
