# The platform watch

Roblox and Luau ship every week, the community's tools every few weeks, and Rust every six weeks; announcements and docs change any day. Claude cannot tell how much time has passed since its training, so it cannot know what is current. Four things keep Rivet current without relying on memory:

1. **The log**, [log.md](log.md): what was last read from each source, with bookmarks in its top lines.
2. **The daily watch**: a scheduled task that reads every source from its bookmark, writes an entry in the log, sorts each item by what it changes for a game or for us, and gives each that changes something a row in the finds.
3. **[The finds](finds.md)**: what Roblox offers, each once, with who tries it, what we wait for or why not. `python3 tools/finds.py` asks each day which of them woke.
4. **The start-of-session line**: `tools/platform-age.py` prints today's date and the log's age when a session starts, and says so loudly when the log is more than two days old, when the tests run on an older Luau than the log knows, or when the compiler is built with an older Rust.

A Luau or Roblox fact used in a decision comes from the log, these notes or the live source, with its version and date.

## Sources

**Roblox**

| What | Where | Notes |
|---|---|---|
| Release notes | `https://devforum.roblox.com/c/updates/release-notes/62.json` | One topic per weekly release, linking `https://create.roblox.com/docs/release-notes/release-notes-<number>`. The notes are in that page's `__NEXT_DATA__` JSON, one object per note with its text, type and status. **A note is live when its `RolloutStatus` says Live, or when it has none and `Status` does**: `Status` alone stays at Pending. The same as text, no scraping: `https://create.roblox.com/docs/en-us/updates/pending.md`, and what went live in a week, `/docs/en-us/updates/<that week's Monday>.md`. Bookmark `roblox`. |
| Announcements and RDC | `https://devforum.roblox.com/c/updates/announcements/36.json` | Features, betas, deprecations, limits, RDC news, and a weekly recap. Bookmark `announcements_through`. |
| Roblox's Luau posts | `https://devforum.roblox.com/c/updates/luau/438.json` | Luau betas and releases on Roblox, posted here and not in the announcements. Read with them, same bookmark. |
| API changes by version | `https://setup-rbxcdn.github.io/ref/updates/index.html` | A community site: each client version with the API members it adds, removes and changes, often before a release note. |
| Client files by version | `https://github.com/MaximumADHD/Roblox-Client-Tracker`, branch `roblox`, through git | A community mirror: `API-Dump.json`, `LuauTypes.d.luau`, `FVariables.txt` (flag names without values). A new `FFlagLuau...` name hints at Luau work before any post. Flag values come from `clientsettingscdn.roblox.com/v2/settings/application/<app>`. |
| Open Cloud and Creator Hub | `https://create.roblox.com/docs/cloud/reference/features/<feature>.md`, and other docs pages with `.md` added | Each page starts with a `last_updated` line, which moves on every page at once when the site is rebuilt; the entry keeps a hash of each page's text without that line, so a run can tell a rebuild from a change. Since the week of 2026-12-07 Roblox also lists each week's endpoint changes, a page a week, `https://create.roblox.com/docs/cloud/updates/<that week's Monday>.md`: read every one since the bookmark, one log line per feature. Read again every page Rivet relies on: `luau-execution` and `places` now, and any added later. Their source is `Roblox/creator-docs` through git, which can lag the live site by days. Bookmark `docs_through`. |
| Roblox's index for AI tools | `https://create.roblox.com/docs/best-practices.json`, named by `https://create.roblox.com/docs/llms.txt` | Features with a `status` (stable, beta, deprecated), what each replaces, a date and its post. Compared each day with the list in the newest entry that holds one: a feature that is new, or whose status changed, gets a line. |
| Search of the docs | `https://create.roblox.com/docs/api/search?q=...` | Answers in JSON, to find a page. |
| What Roblox's engineers answer | `https://devforum.roblox.com/user_actions.json?username=WheretIB&filter=5`, and the newest topics of `https://devforum.roblox.com/c/bug-reports/engine-bugs/28.json` that a member of the staff answered | **Something switched off, or broken for everybody, is said only here.** Native code was off for 23 days before we knew (8 to 31 December 2026). `WheretIB` works on Luau; whoever else of the staff answers there about Luau, servers or drawing is added to this row. `PlumJar` answers about textures, `yungzrk` about crashes. Staff have `primary_group_name` `Roblox_Staff`. Ask for a topic's last posts by their ids, from `post_stream.stream` of `t/<id>.json`: `posts.json?post_number=99999` leaves the newest one out. Bookmark `announcements_through`. |

The last two can be wrong, the owner warns, and leave things out. They say where to look: a fact is taken only from the page or post behind them, or from our own measurement. Where those disagree, the measurement counts and the log says so.

**Luau**

| What | Where | Notes |
|---|---|---|
| Releases | `https://github.com/luau-lang/luau`, through git | `git ls-remote --tags --refs`, then fetch the tag shallowly and read the commit "Sync to upstream/release/<number>": its message is the release notes. Bookmark `luau`. |
| RFCs | `https://github.com/luau-lang/rfcs`, through git | Merged RFCs are files; open ones are pull requests, seen through `refs/pull/*/merge` and `refs/pull/*/head`. A feature Luau is about to gain can collide with a Rivet form. Bookmark `rfcs`. |
| Lute | `https://github.com/luau-lang/lute`, through git | Luau's runtime outside Roblox (pain 31): tags and commits since the bookmark `lute`. |

**The community.** New versions, never single commits, of the tools Rivet stands in for or competes with, read through `git ls-remote --tags` of each repository, or its registry. Bookmark `community`; each tool's version is written in the entry.

| Tool | Why | Where |
|---|---|---|
| Rojo | Builds places and syncs them to Studio, which Rivet has done itself since step 8 (pain 33) | `rojo-rbx/rojo`, or the crates.io index `index.crates.io/ro/jo/rojo` |
| Wally, pesde | Package managers Rivet competes with (pain 34) | `UpliftGames/wally`, `pesde-pkg/pesde` |
| luau-lsp | The editor support Rivet competes with (pain 32) | `JohnnyMorganz/luau-lsp` |
| Alloy | A rival language | `alloy-luau` |
| roblox-ts, Flamework | A rival language and its main framework (pain 24) | npm: `roblox-ts`, `@flamework/core` |

A library in the benchmarks (`bench/targets/repos/commits.json`) is read again before it is next used, not each day. Roblox's own samples, [Roblox/resources](https://github.com/Roblox/resources), are looked at when a tag or a folder is new.

**Rust.** `https://static.rust-lang.org/dist/channel-rust-stable.toml`: the `date` line, and `version` under `[pkg.rustc]`. Bookmark `rust`.

**What strangers write to us.** This repository is public: `gh api 'repos/abidbmt/rivet-lang/issues/comments?since=<the last run>&per_page=100'` and the new issues and pull requests, each whose writer is neither the owner nor a bot. A real fault gets a row in [finds.md](finds.md). Nobody is answered without the owner's yes, and no code of theirs is taken in.

GitHub's API can be closed to a session for repositories not attached to it, while `git` reads of a public repository still work. A fact from a community source says so.

## A run of the watch

**While the owner's page says that nothing goes to Roblox** (`anvil/owner.md`, "What holds", read before each run), only public pages are read: no server, no upload, no question with our key. Steps 9 to 11 rest then, and so does whatever a row in the finds or a date would try with the key. The entry names each as "not run", never as quiet, and the sources still count as read.

1. **Read each source from its bookmark** in the log's top lines, not from a fixed number of days back.
2. **Earlier posts updated in place.** Roblox sometimes announces a release by editing an earlier post (on 2026-12-02 the `if local` beta post became "[Full Release]"). In the announcements and the Luau posts, also read every topic whose `bumped_at` or `last_posted_at` is after the bookmark, and for each the first post's `updated_at` (`https://devforum.roblox.com/t/<id>.json`). A title change such as "[Beta]" to "[Full Release]" is the usual sign.
3. **A source that cannot be read is written as unreadable**, by name. It is never reported as a quiet week, and `checked` does not move unless every source was read.
4. **One line per new item, read from its own page**, never a row of several and never from its title alone: its date, title and link, what changed, its kind, and the reason. Each line answers three questions: can it harm the account, a save or a game that is out; what can a game look, sound, feel or run better with; what can we make or test better with it? Not only what the language can do with it: asked that alone, the watch passed over drafts, versions of assets and Studio without a window. The kinds:
   - **Breaks**: something deprecated or changed that Rivet, its tools or a game relies on. It names its deadline.
   - **Opens**: something Rivet or its tools could not do before, such as an Open Cloud API the `rivet` command could use.
   - **Faster**: a Luau or native-code change that lets the compiler write faster Luau, or moves the speed bar.
   - **Shows**: something a game's look, sound, feel or speed could use, such as a new property of a light, a decal or a sound, or cheaper beams. A server says whether it can be set there (`python3 tools/roblox-run.py`).
   - **Eases or adds a pain**: an entry on the pain list ([pains.md](../pains.md)), by number, that Roblox eases, or a new pain.
   - **A rival moved**: a new version of a tool or library Rivet compares against, read again before it is next used.
   - **Harms**: something that can cost the account, a save or a game that is out. It goes to the owner at once.
   - **Nothing**: none of the above, with a reason that is about games too. "Nothing yet" is no verdict: it is a WAITS, with what wakes it.

   The reason names a form in language.md, a choice in decisions/, a compiler stage, a tool, a game, a pain, or why nothing. Items from before the bookmarks were the one-time sweep's (14 December 2026), not the watch's.
5. **Write the entry at the top of the log** and move the bookmarks.
6. **Correct the reference.** An item that makes a line in `luau.md`, `luau-coming.md`, `roblox.md` or `roblox-coming.md` wrong gets that line corrected in the same commit, citing the entry's date. The reference describes the platform and decides nothing.
7. **[The finds](finds.md).** First `python3 tools/finds.py`: each row that woke is read again at its source, and changed or taken out in this run's pull request. Then every item of today that isn't Nothing gets a row, or changes the one it has. It ends in TRY with the piece of work that tries it, in WAITS with what wakes it, or in NO with a reason that can turn false. The watch starts no thread and no piece of work: the plan says what comes next. Only what breaks something that runs now is mended in the run, or goes to the thread that leads.
8. **What only Studio has**: `python3 tools/studio-only.py --new` says of each beta in [studio-only.txt](../compiler/roblox/studio-only.txt) whether it may be over, and names the betas the list lacks. Read the post of each it names. A full release takes its lines out of the list, so that Rivet stops warning; a new "[Studio Beta]" post with a class or a property goes in, only if the post says that players don't have it; and the table in [roblox.md](roblox.md#what-only-studio-has) follows. A wrong warning is worse than none.
9. **What Roblox doesn't tell**: `python3 tools/traps.py --due --write` asks a real server, once a week, whether each entry of [the traps](../docs/guides/traps.md) still holds, and dates those that do. Without `--due` when an item read today is about something the page names. An entry that no longer holds is taken out in this run's pull request.
10. **Run the games on today's server**, as "Today's server" below says: `api.txt` moved to the server's build when it is newer, then every game's checks on Roblox and the stand-in's probe, their lines in the entry.
11. **Whether Roblox refused one of our files since**: `rivet assets examples/<game> --check` for every example with an `assets.lock`, and those whose packages have one. A refusal is a Harms item: it goes to the owner at once, and nothing more goes up from any game.
12. **When the Luau bookmark moved, move the tests; when the Rust bookmark moved, move the compiler**, as the two sections below say.
13. **Open a pull request and merge it when the tests pass** (`python3 tools/land.py <number>`).
14. **A date that Roblox set or moved** goes into the calendar in the project's `anvil/owner.md`, "Dates that Roblox has set". What Harms or Breaks is told to the owner that day, with what it can lead to. Anything else waits in the finds: no message for a quiet day.

## Today's server

A new Roblox meets a game first on its live servers: on 2026-12-15 they ran 0.751 while Studio and players had 0.750 ([research/roblox-changes.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/roblox-changes.md)). So each run asks a server, not Studio, and runs the games there:

```sh
eval "$(sh tools/build-luau.sh)"     # the script's tests need Luau
python3 tools/roblox-watch.py --api
```

1. **The server's build**: `version()` on a server of the test place, written in the entry as "Today's server: Roblox 0.751.0.7511587".
2. **`api.txt` follows it** (`--api`): when the server's build is newer than `compiler/roblox/api.txt`'s, it is written again from that build's dump in the Roblox-Client-Tracker and creator-docs at its newest commit ([compiler/roblox/README.md](../compiler/roblox/README.md)), and `rivet check` runs on every example. [docs/reference/builtins.md](../docs/reference/builtins.md) names that build near its top, as `api.txt`'s second line does: write the new one there, and run the whole `cargo test` after, not a part. The new `api.txt` goes in this run's pull request; an example that no longer compiles is a Breaks item.
3. **Every game's checks on Roblox**: `rivet test <game> --roblox` for each example with tests, and `tests/cases/kits`; those that reach Roblox run on one running server of today's build. Their results and the build each last passed on are kept in [roblox-checks.tsv](roblox-checks.tsv), committed with the entry.
4. **The stand-in's questions**: `tests/standin/check.py`, Roblox's answers against the stand-in server's, some 36,000 in 95 files ([tests/standin](../tests/standin/README.md)); an answer that moved is a Breaks item for the stand-in.

A game whose checks passed on the last build and fail on this one is a Breaks item, naming both builds and the failing tests, as the script prints it; its deadline is now, since players' servers already run the build. A check that fails on two builds in a row is known already, and is not written twice. `rivet test <game> --roblox --next` is for a thread to name a switch, not for the daily run: it saves versions of a place.

## Keeping the tests on the newest Luau

The tests run on the newest Luau release, named in one place, `tools/luau-version`.

1. `eval "$(sh tools/build-luau.sh <new>)"` builds the new release; then `cd compiler && cargo test`.
2. **Every case passes**: write the new release in `tools/luau-version`, and the test line in the entry.
3. **A case differs, or the release does not build**: leave `tools/luau-version`, write in the entry which cases differ and how, and tell the thread that leads. Moving is then a small piece of its own, which reads each difference against the release notes and changes expected files only where Luau, not the compiler, is right. The watch never runs `RIVET_ACCEPT`.
4. The watch does not measure speed. A release whose notes touch the compiler, native code or the inliner is written in the entry as one that "may move measured numbers".

A new release never blocks other work: a thread that finds the tests behind goes on with its own work and says so.

## Keeping the compiler on the newest Rust

The compiler is built with the newest stable Rust, named in one place, `rust-toolchain.toml`.

1. Write the new release as `channel` in `rust-toolchain.toml`, then in `compiler/`: `cargo build`, `cargo clippy --all-targets -- -D warnings`, `cargo test`. The case tests check the Luau written at `-O1` against each `x.luau`, so a change in the Luau fails a case.
2. **All pass with no warning**: commit, and write the three results in the entry.
3. **Only Clippy or rustfmt fails**, from a new lint or layout: apply its own fix (`cargo clippy --fix` for that lint, or `cargo fmt`), run the tests again, and go on as in step 2, naming the lint.
4. **Anything else fails**: put `rust-toolchain.toml` back, write what failed, and tell the thread that leads. The Luau must not depend on the Rust that built the compiler, so a difference is a fault to find.

## The scheduled task

"Daily platform watch" runs every day at 06:41 Berlin time, and each run starts a fresh session. Its prompt asks for this file alone, so a change to the steps here reaches the next run without changing the task. It was off from 28 December 2026, 05:14 UTC, while the plan was made, and came back with these steps.

## Outside the watch

- Before work that leans on Luau or Roblox, check the log's age and read what it says has changed for that area.
- Every measurement states the Luau release it ran on and the date.
- When the owner mentions a release or an announcement the log does not have, read it then and add it.
