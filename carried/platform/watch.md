# The platform watch

Luau and Roblox each ship about once a week and announce features in between, and Rust, which the compiler is written in, ships a stable release every six weeks. Claude has no sense of how much time has passed since its training, so it cannot know what is current. Three things together keep the project current without relying on memory:

1. **The log**, [platform/log.md](../platform/log.md): what was last read from the sources, with bookmarks.
2. **The weekly watch**: a scheduled task that reads the sources from the bookmarks and updates the log.
3. **The start-of-session line**: `tools/platform-age.py` prints today's date and the log's age whenever a session starts or is compacted, and says so loudly when the log is more than seven days old, when the tests run on an older Luau than the log knows, or when the compiler is built with an older Rust.

Rule 9 in CLAUDE.md does the rest: a Luau or Roblox fact used in a decision comes from the log or the live source, with its version and date.

## Sources

| What | Where | Notes |
|---|---|---|
| Luau releases | The repository `https://github.com/luau-lang/luau`, read through git | Versions: `git ls-remote --tags --refs https://github.com/luau-lang/luau`. Notes: fetch the tag shallowly (`git fetch --depth 40 --filter=blob:none https://github.com/luau-lang/luau tag <version>`), then read the commit whose subject is "Sync to upstream/release/<number>". Its message is the release notes. GitHub's website and API can be closed to a session for a repository that is not attached to it, while git reads of a public repository still work. |
| Luau language changes on the way | The repository `https://github.com/luau-lang/rfcs`, read through git | Merged RFCs are files in the repository, and the bookmark is the newest commit read. A feature Luau is about to gain can replace or collide with something Rivet designs. Open proposals are pull requests, which git alone does not show. |
| Roblox release notes | `https://devforum.roblox.com/c/updates/release-notes/62.json` | One topic per weekly release. The topic only links to `https://create.roblox.com/docs/release-notes/release-notes-<number>`. On that page the notes are in the `__NEXT_DATA__` JSON under `props.pageProps.data.releaseNoteContents.content`, one object per note with its text, type and status; the visible HTML does not hold them. |
| Roblox announcements | `https://devforum.roblox.com/c/updates/announcements/36.json` | New features, betas, deprecations, limits. It carries a weekly recap topic. |
| Roblox's Luau posts | `https://devforum.roblox.com/c/updates/luau/438.json` | A DevForum category of its own, opened 2026-11-11. Luau betas and releases on Roblox are posted here and not in the announcements, and the weekly recap links them under a "Luau" heading. Read with the announcements, under the same bookmark `announcements_through`. Added on 2026-11-13, when the export beta was found here only through the recap. |
| Roblox API changes by version | `https://setup-rbxcdn.github.io/ref/updates/index.html` | A community site, not Roblox's. Each client version, with its date and the API members it adds, removes and changes, read from the version's API dump; for example 2026-11-16, v0.748.0.7481526. Read every version after the bookmark `roblox`. It shows changes the release notes leave out, and it shows them as soon as a version is built, before a note goes live. The rest of `ref/` is a reference of every class, enum and type, for looking one up. |
| Roblox client files by version | The repository `https://github.com/MaximumADHD/Roblox-Client-Tracker`, branch `roblox`, read through git | A community mirror of what each client version ships. Each commit's subject is a version, such as "0.748.0.7481526". It includes `API-Dump.json` and `Full-API-Dump.json`, `LuauTypes.d.luau` (the type definitions Studio gives Luau) and `FVariables.txt` (the names of the client's flags, without their values). Read it with `git fetch --depth <n> --filter=blob:none ... roblox`, then diff the files between the commit for the bookmark's version and the newest commit. A new or removed `FFlagLuau...` name shows Luau work arriving in Roblox's build before any post does. It is not every flag, and names come and go: on 2026-11-24 `FFlagLuauConst2` and `FFlagLuauExportValueSyntax4`, which the public feeds carry, were not in it, and 748 restored many names 726 had dropped ([log](../platform/log.md), 2026-11-24). Read a name's first appearance as a hint, and a flag's value from the feeds `clientsettingscdn.roblox.com/v2/settings/application/<app>`. |
| Rust stable releases | `https://static.rust-lang.org/dist/channel-rust-stable.toml` | The newest stable release: its `date` line, and `version` under `[pkg.rustc]`, such as `1.100.0 (0ef1bc386 2026-11-09)`. Every release is a tag: `git ls-remote --tags --refs https://github.com/rust-lang/rust`. The notes are `RELEASES.md` in that repository, under the release's heading. Bookmark `rust`. Added on 2026-11-22, when the compiler was found built with 1.97.0 while 1.100.0 was out ([compiler/toolchain/](../compiler/toolchain/README.md)). |
| Roblox deploy history | `https://setup-rbxcdn.github.io/` | A community archive of Roblox's `DeployHistory.txt` for Windows and Mac, with the version hashes resolved. It says when a version was deployed. Use it to date a version, and leave it out of the weekly read. |

On 2026-11-12 all four sources were read this way successfully, with plain `curl` and `git` from a cloud session. On 2026-11-21 the owner added the last three. That day they could be read the same way: the two pages answered with `curl`, and the tracker answered to `git fetch`. They are not Roblox's own sources. A fact taken from them says so, and where it matters it is checked against Roblox's release notes or the API dump. A topic's posts are at `https://devforum.roblox.com/t/<id>.json`.

## A run of the watch

1. Read each source from its bookmark in the log's top lines, not from a fixed number of days back.
1a. **Earlier posts updated in place.** Roblox sometimes announces a release by editing an earlier post rather than posting a new topic: on 2026-12-02 the `if local` beta post became "[Full Release]" with an update at its top, and the run of 2026-12-05 missed it until the owner pointed it out. So in the announcements and the Luau posts, also read every topic of the category list whose `bumped_at` or `last_posted_at` is after the bookmark, and for each the first post's `updated_at` (`https://devforum.roblox.com/t/<id>.json`, `post_stream.posts[0]`); a first post edited after the bookmark is read again, its title and its dated updates first. Title changes such as "[Beta]" to "[Full Release]" are the usual sign.
2. A source that cannot be read is written in the entry as unreadable, by name. It is never reported as a quiet week, and `checked` does not move unless every source was read.
3. For each new item write one line: its date, its title, a link, what changed, and what it bears on. "Bears on" names a sketch area, an agreed case, a limit in the starting sheet, a file in `reference/` that it makes out of date, or "nothing yet".
4. Add the entry at the top of the log and move the bookmarks.
5. An item that makes a line in the platform reference wrong (`platform/luau.md`, `luau-coming.md`, `roblox.md`, `roblox-coming.md`), such as a feature going live, a flag flipping, an RFC merging or being withdrawn, or a roadmap item shipping or slipping, gets that line corrected in the same commit, with the log entry's date. The reference describes the platform and decides nothing, so the watch may change it; the line's source changes to the new item.
6. An item that bears on an agreed case or on a limit becomes an open question in that area's `README.md` under `sketch/`, with the link. The watch never changes a case itself. The question is worked through the order of work like any other.
7. When the Luau bookmark moved, move the tests to the new release, as the next section says, in the same pull request. When the Rust bookmark moved, move the compiler to the new release, as the section after it says, in the same pull request.
8. **Rebuild Roblox's member list** from the newest API dump and creator-docs, as `tools/roblox-api.py` says at its top, then `cd compiler && cargo build --release` and `python3 tools/test.py`. Where every case passes, commit `compiler/src/roblox-api.txt` and write the dump's version in the entry; where a case differs, put the file back and write which cases differ and why in the entry, and the move is a small thread of its own (added 2026-12-13 by port-api-gaps, which rebuilt it on 0.750.0.7502041).
9. Tell the owner only when step 6 produced something, with the code it touches, or when step 7 could not move the tests or the compiler. Otherwise the log is the report.

What to look for: new or changed Luau syntax, types and built-ins; changes to the compiler, the native code generator or performance that move what "carefully optimized Luau" means; deprecations; new, changed or removed engine APIs; changed limits such as script size, remotes and data stores; Studio changes that affect how compiled code gets into a place.

## Keeping the tests on the newest Luau

The tests run on the newest Luau release. Which one is written in one place, [tools/luau-version](../tools/luau-version), and `tools/platform-age.py` says at every session start when the log knows a newer release than that file. The owner, 2026-11-22: "we need to make sure that its always on the latest version if possible".

The watch moves them in the week a release comes out:

1. `eval "$(sh tools/build-luau.sh <new>)"` builds the new release from its tag, then `python3 tools/test.py` runs every test on it, with the compiler of main built.
2. **Every case passes**: write the new release in `tools/luau-version` and its commit and date in [tests/README.md](../tests/README.md), and say so in the entry, with the test line's output.
3. **A case differs, or the release cannot be built**: leave `tools/luau-version` as it is, write in the entry which cases differ and how (or why it could not be built), and tell the owner. Moving to that release is then a small thread of its own: it reads each difference against the release notes, says whether the new Luau or the compiler is at fault, and changes the expected files only for the first. The watch never runs `--accept`.
4. The watch does not measure speed. Every measurement names the release it was run on, and a release whose notes touch the compiler, the native code generator or the inliner is written in the entry as one that "may move measured numbers", naming the measurements that lean on them. Re-measuring is its own thread, proposed to the owner; the last one, on 0.748, is [sketch/02-types/build/luau-0748/](../sketch/02-types/build/luau-0748/README.md).

A new release never blocks other work: a thread that finds the tests behind goes on with its own work on the release they run on, and says so. The old project made every release turn the checks red for everyone, and that is not repeated.

## Keeping the compiler on the newest Rust

The compiler is built with the newest stable Rust. Which one is written in one place, [rust-toolchain.toml](../rust-toolchain.toml), which rustup reads for every `cargo` and `rustc` run in the repository and fetches when it is missing. `tools/platform-age.py` says at every session start when the log's bookmark `rust` is newer than that file. The owner, 2026-11-22: "Ive also realised that we are using an older Rust toolchain".

The watch moves it in the week a stable release comes out, patch releases such as 1.98.1 included:

1. `sh tools/rust-compare.sh` builds the compiler of main with the pinned release and with the newest stable one, each in a folder of its own, runs both on every Rivet file in the repository, and says how many write something different: other Luau, another report or another exit code.
2. Write the new release as `channel` in `rust-toolchain.toml`, then `cd compiler && cargo build --release`, and `python3 tools/test.py`.
3. **No file differs, the build gives no warning and every case passes**: commit the file, add a section to [compiler/toolchain/README.md](../compiler/toolchain/README.md) with the three outputs, and say so in the entry.
4. **Only Clippy or rustfmt fails**, because the release brought a new lint or layout: apply its own fix (`cargo clippy --fix` with that lint alone, or `cargo fmt`), run `python3 tools/test.py` again, and go on to step 3 if it passes; the entry names the lint. Where there is no such fix, go on to step 5.
5. **A file differs, the build fails or warns, or a case fails**: put `rust-toolchain.toml` back, write in the entry which files or cases differ and how, and tell the owner. Moving to that release is then a small thread of its own. The Luau the compiler writes must not depend on the Rust it was built with, so a difference is a fault in the compiler (or, rarely, in Rust) to find, and an expected file changes only when Rivet's answer does.
6. The watch does not measure speed. While step 1 finds no file that differs, every speed number in the sketch stands, because each is a time of the Luau, which is the same. The only number Rust's own code gives is the Rust row of [research/compiler-language/](../research/compiler-language/README.md); a release whose notes speak of code generation or LLVM is written in the entry as one that "may move" it, and re-measuring it is proposed to the owner, as on 2026-11-22.

One run is one session, with no helpers, and it reads only what is new since the bookmarks.

## The scheduled task

Set up on 2026-11-12 in the project as "Rivet platform watch". It runs every Saturday at 14:39 Berlin time (the task is set in Europe/Berlin, so in UTC it is 13:39 in winter and 12:39 in summer), after the week's Roblox release and Luau sync, and each run starts a fresh thread in the project. Its prompt:

> Run the platform watch as docs/platform-watch.md describes: read each source from the bookmarks in platform/log.md, write the new entry, move the bookmarks, and commit the change. Report a source you could not read as unreadable. Message the owner only if an item bears on an agreed case or on a limit in the starting sheet.

The prompt sends each run to this file, so steps 7 and 8 of "A run of the watch", moving the tests to a new Luau and telling the owner when that fails, reach it from here. On 2026-11-22 a thread tried to add them to the prompt itself; the task's prompt cannot be changed from a thread, only by deleting the task and creating it again, which was not done.

## Outside the watch

- Before an area starts, check the log's age, and read what the log says has changed for that area since the files in `reference/` were written.
- Every piece of research and every measurement states the Luau version it was run on and the date.
- When the owner mentions a release or an announcement the log does not have, read it then and add it.
