# The pains, ranked by real code and real bug fixes

Plan steps 1 and 2, done 2026-12-14. The whole ranking, per kind of project, is in [ranking.md](ranking.md). Pains 41 to 67 were found the same day, after the first 40, and measured the same way: where each came from is in [new-pains.md](new-pains.md).

## The answer

Overall, the mean of the four kinds (games, libraries, frameworks, tools), out of 67:

| Place | Pain |
|---|---|
| 1 | 35. No official build, test or CI command |
| 2 | 1. Unexpected `nil` |
| 3 | 30. Tooling is a kit put together by hand |
| 4 | 40. Interface code by hand; the screen kept in step by hand |
| 5 | 3. Types optional and unchecked at run time |
| 6 | 24. `require` paths and load order by hand; frameworks |
| 7 | 4. No real enums or cases with data |
| 8 | 33. No official sync tool that fits |
| 9 | 8. Errors are plain text; `pcall` loses what went wrong |
| 10 | 2. A typo reads `nil` or makes a global |

In games alone: 40 (interface code), 35 (build and CI), 1 (`nil`), 19 (`WaitForChild` and `FindFirstChild` chains), 24 (`require` and load order). The highest of the new pains in games are 42 (forking Roblox's character scripts) at 8, 65 (trades across two saves) at 9, 48 (animations and sounds) at 11 and 41 (input per device) at 12. Overall, 41 is the only new one in the top 20, at 20.

At the bottom of the first 40, with almost no code and almost no fixes in any kind: 15 (shared code duplicated), 23 (saving `Vector3` and `CFrame`), 22 (save migrations), 25 (circular requires), 37 (native code by hand), 11 (checking what a client sends). Below them sit new pains that hurt live games more than open code: 57, 43, 63, 44, 46 and 51 (new-pains.md, "Limits").

Read the order with its limits, below. The biggest: only 25 games, and the tooling pains (30, 32 to 35) count lines of config files, not Luau.

## What was counted

| | |
|---|---|
| Projects listed | 1,168: every repository of the collected projects (`carried/research/real-code/scan/`: the registries, the Discord, npm) |
| Cloned | 1,046, with their whole history; 122 could not be cloned |
| Kinds | 523 libraries, 189 tools, 37 frameworks and 21 games in Luau; 240 libraries, 21 tools, 11 frameworks and 4 games in roblox-ts |
| Code | 2,884,168 lines of Luau (tests left out), 1,090,847 lines of Luau tests, 624,854 lines of roblox-ts TypeScript. A file copied into several projects counts once: 156,440 lines were copies. |
| Commits | 120,280; 14,272 of them are bug fixes that change code or a tool's config (5,959 more changed only docs and are left out) |

Each project's entry in `out/code.json` names the commit counted (`head`) and its license.

## How each number is made

1. **A detector per pain** ([pains.py](pains.py)). Patterns over lines of code with comments removed, over bug-fix messages, and over the diffs of small fixes. Each pain is one of four kinds:
   - *workaround*: code that exists only because of the pain (a `nil` guard, a Maid, a retry loop);
   - *exposure*: code that carries the pain's risk (every `FindFirstChild`, every `task.spawn`): pains 10, 19, 20, 24;
   - *config*: lines of the tool files the pain makes a project write (`selene.toml`, `default.project.json`, `wally.toml`, CI workflows): pains 30, 32 to 35;
   - *fixes only*: the pain leaves no code of its own (a typo, the register limit, a rename, a multiplayer bug): pains 2, 9, 27, 29.

   The new pains' kinds are in [pains.py](pains.py); three of them leave no code of their own and count fixes only: 57, 65, 67. Pain 15 counts the lines of files that are the same in a project's server and client folders. The new detectors leave out six repositories that re-implement Roblox's engine or list its whole API (`_ENGINES`): their code is Roblox's side of a pain.
2. **Code** ([code.py](code.py)). For each project, the lines that match each pain, per 1,000 lines of its code.
3. **Bug fixes** ([fixes.py](fixes.py)). A bug fix is a commit whose first line says it fixes something, not a merge, a bot's commit or a version bump, that changes code or config. A fix gets a pain from its message, or from its diff: in a fix with at most 40 added lines of code, an added line that matches the pain's code patterns; or a removed and an added line that differ in one telling way (a name one or two letters off and gone from the file after the fix, `.` for `:`, `pairs` for `ipairs`, a remote's name); or the files it changes (only tests, only config, only Lune scripts). A commit found in several repositories counts once. The fixes that match no pain are in `out/unmatched-fixes.json`, to find the next pains in.
4. **Kinds** ([kinds.py](kinds.py)). Rules read each project's name, README, manifests and main language; 191 projects are sorted by hand in [kinds-hand.tsv](kinds-hand.tsv), each with its reason. The result is [kinds.tsv](kinds.tsv).
5. **Precision** ([precision.tsv](precision.tsv)). For each detector, a random sample of what it matched was read and each item marked as the pain or not: 20 lines of code per detector, 10 fixes per kind of evidence (20 for `nil` fixes found by their diff). 3,442 items in all, 1,503 of them for pains 41 to 67; each with its verdict is in `out/precision-samples.json`. Every count is scaled by its detector's precision. TypeScript samples leave tools out, as the roblox-ts group does.
6. **The ranking** ([rank.py](rank.py)). In each kind, a pain's code number is the mean over projects with at least 300 lines, so one big repository does not decide a kind. Its fix number is the mean share of each project's fixes, over projects with at least 10 fixes. Each kind ranks the pains on code and on fixes; a pain's score is the mean of its two places. The overall order is the mean score over the four kinds, so games count as much as libraries though there are fewer. roblox-ts projects are ranked on their own, tools left out, and do not enter the overall order.

## Limits

- **Only 25 games** (21 in Luau, 4 in roblox-ts), and only 9 with ten or more fixes. Libraries, at 523, decide much of what the collection says. Games are a column of their own for that reason.
- **Config is not Luau.** Pains 30 and 32 to 35 count lines of TOML, JSON and YAML against lines of code. Few projects write them, but those that do write many: in games pain 35's mean is 26.8 lines per 1,000 while its median is 0. Their places say how much of a project's text goes to tooling, not that tooling costs more than `nil`.
- **Exposure is not cost.** Pains 10, 19, 20 and 24 count every use of the risky form, not only the uses that go wrong.
- **Detectors miss things.** 5,623 of the 14,272 fixes match no pain. Precision is measured; recall is not. Pains whose fixes are hard to see in a diff (17, 29) may be under-counted.
- **The sample is small** for some detectors: 3 fixes for pain 9, 4 for pain 23's messages. A precision of 0 (pain 38's fixes) means none of those read was the pain.
- **npm tarballs are left out.** The 353 roblox-ts packages with no repository are compiled Luau with no history.
- **Unlicensed code is only counted.** Lines from the 68 projects without a license are blank in the sample files; the repository, path and commit find them.

## Running it

```sh
cd research/pains
sh clone.sh /tmp/rc/repos                          # about 6 GB
python3 code.py /tmp/rc/repos out/code.json        # about 18 minutes
python3 kinds.py /tmp/rc/repos out/code.json       # writes kinds.tsv
python3 fixes.py /tmp/rc/repos out/fixes.json      # about 10 minutes
python3 rank.py                                    # writes ranking.md and out/ranking.json
python3 samples.py code-luau 19 20                 # read a detector's sample: code-luau, code-ts, fix-msg, fix-diff, fix-both
sh new/devforum.sh /tmp/df                         # DevForum's top topics, into new/devforum.tsv
```

The clones are of each repository's default branch on the day they were made, so a later run counts a little more. `out/code.json` names each commit counted.
