# Carried over from the old repository

Copied once on 13 December 2026 from `abidbmt/rivet` at commit `bced0d00`, as plan.md's "What carries over" lists. None of it is a decision about Rivet. The setup step decides where each piece finally lives, and may drop what turns out unused. The old repository stays as it is, as a record; nothing here needs it attached.

| Folder | What it is | Old place |
|---|---|---|
| [tools/](tools/) | `measure/` is a host built on Luau's VM that measures memory, frames and the collector, with `measure.py` and its old stage drivers as examples | `tools/` |
| [bench/wave-step/](bench/wave-step/) | The 50,000-enemy step: the hand-written Luau bar (`bar.luau`), the bench world (`bench.luau`), the Roblox stand-in it runs on, and the old runs (`bench.out`) | `sketch/stages/1-wave-step/luau/`, `tests/stage1/roblox.luau` |
| [ports/](ports/) | Seven pieces of licensed open-source Roblox code (Chickynoid, decimal, jecs, rbx-cryptography, a simple game, Vesteria's damage manager, Welcome To Hell's activation), each with its original in `original/` with its license, a play harness, a Roblox stand-in and expected output | `tests/ports/` |
| [research/alloy.md](research/alloy.md) | Notes on Alloy, read at 0.1.9. Alloy is at 0.2.1 now: read it again before taking anything from it | `research/alloy.md` |
| [research/real-code/](research/real-code/) | About 1,040 open-source Roblox repositories from Wally, pesde, Ember, npm's `@rbxts` packages and the Roblox OSS Community Discord, and 353 npm packages counted from their tarballs, with counts for each, and the scripts that collected and counted them | `research/real-code/` |

## Moved out since

- `tools/build-luau.sh` and `tools/luau-version` moved to the top-level `tools/` on 13 December 2026, when the new compiler's tests started using them.
- Game 2's bar is the top-level [bench/wave-step/](../bench/wave-step/README.md), written on 14 December 2026 for the new game's step; `bench/wave-step/` here stays as the old record.
- `platform/` moved to the top-level [platform/](../platform/README.md) on 13 December 2026, with the watch's steps rewritten for the new repository as `platform/watch.md`, and `tools/platform-age.py` with it.
- decimal, jecs, rbx-cryptography (as `sha256`) and Chickynoid moved to the top-level [ports/](../ports/README.md) on 14 December 2026, written in this Rivet, with their originals and expected output; their old harnesses, benches and old Rivet were dropped. simple-game followed the same day.

## Left out on purpose

- Every Rivet file (`.rivet`) and every expected compiler error. They are written in the old Rivet, whose forms do not carry over.
- The old method: CLAUDE.md, `docs/`, `sketch/`, pick notes, pages, the queue, `tried/` tags.
- The old compiler.

## Read with care

- **The old READMEs** in `ports/`, `bench/`, `tools/measure/` and `research/real-code/` describe the old project's Rivet, its answers and its paths. Read them for what the code is and where it came from, not for how Rivet should look.
- **`bench/wave-step/bar.luau`** is careful hand-written Luau with the old Rivet's meaning, such as when a step stops. It is a starting point for game 2's bar, not the bar itself.
- **Besides `original/`,** a port's `.luau` files are the old harness, and some, such as `rbx-cryptography/sha256.luau`, are Luau the old compiler wrote. The originals and their expected output are what matter.
- **Paths** in scripts point at the old layout and need fixing before they run.
