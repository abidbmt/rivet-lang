# Platform reference

What Luau and Roblox are today and what they have announced, read from their own sources on 2026-11-12. Claude's memory of both is older than the platform, so a fact about Luau or Roblox comes from here, from [log.md](log.md) or from the live source, never from memory, and is tried here before anything is built on it. What comes from outside is a hint until then. What isn't checked is called a guess.

Nothing here is a Rivet decision. Where a line says what a fact "touches", that names a part of the language or the toolchain a later thread may want to read it for, and recommends nothing.

| File | What it holds |
|---|---|
| [luau.md](luau.md) | The Luau language and runtime as of release 0.746, and which parts a Roblox game can use today. How it got here, release by release, from 2021. Releases 0.700 to 0.748 read again on 2026-11-24, and 0.600 to 0.699 the same day. |
| [luau-coming.md](luau-coming.md) | What Luau is working on: merged RFCs not yet shipped, the Luau team's own open proposals and prototypes, a withdrawal, and the community proposals with no sign of work. |
| [roblox.md](roblox.md) | The Roblox engine as it bears on scripts and compiled code: what shipped from release 640 (2024-08-29) to 745 (2026-10-27), grouped by topic. Releases 700 to 748 read again on 2026-11-24, with each note's status that day, and 600 to 639 read the same day. |
| [roblox-coming.md](roblox-coming.md) | What Roblox announced at RDC 2026 (2026-09-11) and put on its Creator Roadmap, and what it has said is in beta or being removed. |
| [tried.md](tried.md) | Ways to find out what Roblox does that failed: why, and whether the limit was impossible, an unclear law, a provider's rule or our own caution. Read before a new try. |
| [finds.md](finds.md) | What Roblox offers a game or us, each once: who tries it, what we wait for, what we turned down and why. `python3 tools/finds.py` says which woke. |
| [log.md](log.md) | The daily platform watch (weekly until 2026-12-13). Its first full run covers Roblox 746 and 747 and announcements from 2026-10-27. The deep run of 2026-11-24 reads back over Luau 0.700 to 0.748, Roblox 700 to 748, the RFCs merged in that year, Roblox's Luau flag names by version, and Rust 1.97 to 1.100; a second back-read the same day reaches Luau 0.600, Roblox 600, the RFCs from 2023-10 and Rust 1.83. |

## How these files were made

One reading pass on 2026-11-12, by one thread, with no helpers. Every source was read through a script, not from memory. The raw text was kept in the session for the review but is not in the repository; the commands below regenerate it. Not saved, so not re-checked by the review: the staff quote on Pending statuses (t/4876745), the server CPU, Extended Services and Data Stores limits posts, the 2025 runtime recap, and the dates of the DevForum posts, which come from search results.

- **Luau releases.** The commit messages titled "Sync to upstream/release/<n>" in `github.com/luau-lang/luau`, read through git: 242 release notes, 501 (2021-10-29) to 746 (2026-11-06). The 0.746 source was checked out to list its feature flags. The [Luau runtime recap for 2025](https://luau.org/news/2025-12-19-luau-recap-runtime-2025) on luau.org.
- **Luau RFCs.** The 93 merged RFC files in `github.com/luau-lang/rfcs`, with the date each was added. The open proposals were read from git's pull request refs: every pull request that still has a `refs/pull/<n>/merge` ref (97 of them), with its files, authors and last commit date. GitHub's website and API were closed to this session, so pull request titles, labels, reviews and open or closed state could not be read. "Open" here means "still has a merge ref", which GitHub keeps for open pull requests.
- **Roblox release notes.** The 106 pages `create.roblox.com/docs/release-notes/release-notes-<n>` for 640 to 745, from their `__NEXT_DATA__` JSON (the notes carry no dates). Dates come from the DevForum release-notes topics, category 62.
- **Roblox announcements.** DevForum search and first posts (`devforum.roblox.com/raw/<id>/1`) for the posts named in each file. Not every announcement since 2024 was read: the ones about scripting, the type checker, networking, data and tooling were, by search.
- **What Roblox runs.** `clientsettingscdn.roblox.com/v2/client-version/<app>` and the public flag feeds `/v2/settings/application/<app>` for PC, Mac, Android and iOS players and PC Studio, read 2026-11-12. Game servers' flags are not public, so what a live server has switched on cannot be read directly.
- **Creator Hub pages** where a file quotes one, from their page data.

What could not be read is said where it matters, with where it was looked for.

## Keeping it current

The daily watch in [watch.md](watch.md) adds new releases to [log.md](log.md) and, in the same run, corrects any line in these files that a new item makes wrong (step 5 of a run), citing the log entry. A thread that finds a line out of date between runs corrects it the same way.

Older evidence is in [the repository as it was before the overhaul](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24): [platform/sweep/](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24/platform/sweep), the one-time sweep of 14 December 2026; [platform/large-files/](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24/platform/large-files), how large a script Studio still checks; `research/`, the libraries in the collection compared for each pain; and `carried/`, what came from the old repository.
