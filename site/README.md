# The owner's pages

Plan.md's "Seeing Rivet and saying what you think", as two things the owner opens:

| What | Where | Made from |
|---|---|---|
| The docs, the playground and a page per game: Rivet beside Luau, and its slips with what Rivet says | the artifact "Rivet playground", https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5 (slug `5fdba332-5adb-448b-98bf-c0498aac7c36`) | `page/index.html`, `playground/` (the compiler as WebAssembly), `pages.json`, the examples, `docs/` and language.md |
| language.md, to comment on | the doc "Rivet's forms", https://claude.ai/artifact/CXCDFCKsL4fKLHNR8fPXNq (doc `5d4bbf59-432c-4fc0-8c41-ce735c29eeda`) | `mirror.py` over language.md |

The page's addresses: `#playground` (the start), `#docs`, `#docs-tour-01-first-script` (a page of the docs, its path without `.md`, `/` as `-`; a folder's README is the folder), `#docs-guides-players--the-leaderboard` (a heading on it), `#docs-forms` (language.md); plain names, which the artifact's address keeps, `#games`, `#keep` (a game), `#keep-beside`, `#keep-mistakes`.

## The docs

`build.sh` puts every page of `docs/` and language.md into `docs.json`, in the order the sidebar shows them: the overview and getting started, then the tour, the guides and the reference, each in the order its README links its pages, then the rest. The page reads the markdown itself. Each `rivet` sample has "Open in the playground", which opens the program the page has built up to that sample, by the rules `compiler/tests/docs.rs` builds it with (`new` starts again, `fails` and `warns` stand alone, `-- name.rivet` is that file), with the cursor on the sample. A language.md sample has it only when it compiles alone. A heading's id is GitHub's, so `players.md#the-leaderboard` lands on the same heading on both, and `cargo test --test docs` checks each one is there.

```sh
node site/check.js    # after build.sh: every link between pages lands, every sample opens and compiles
```

## A game's page

Each finished game has `games/<game>.md`. `cargo test --test site` compiles every game, cuts the lines each `beside` names out of its Rivet and the Luau Rivet writes for them (through the line map), applies each `slip` and checks it fails to compile, and writes it all to `pages.json`, which must match: `RIVET_ACCEPT=1 cargo test --test site` writes it again. So a change to the compiler that changes what a page shows changes `pages.json` in the same pull request.

~~~md
# Game 7: The keep

What the game is, in a sentence or two.

## beside: A round's timer
rivet: main.rivet "fn start_round" to "round_left = 0"

What the hand-written Luau has to do that Rivet does for it.

```luau
-- the same thing, written by hand, as a careful Roblox programmer would
```

## slip: A misspelt field
main.rivet: `keep.health` → `keep.helth`

What the same slip does in Luau.
~~~

The line after a `beside` or `slip` heading names its lines or its change. `rivet:` starts at the one line holding the first text and ends at the line holding the second (or the first line), taken on until its brackets close. A slip's old text occurs once in the file; the new may be empty.

## Publishing the page

```sh
sh site/build.sh      # site/build/: index.html, rivet.wasm, pages.json, examples.json, docs.json
```

Then publish `site/build/` (`index.html`, `rivet.wasm`, `pages.json`, `examples.json`, `docs.json`) to the artifact with `publish_files`, `slug` above and `base_version` from `get_artifact`. Do it after a game is added, a page of the docs changes, or the compiler changes what it writes.

## Mirroring language.md

The doc holds language.md as it was last mirrored; that copy is `/mnt/project-files/rivet/language-mirror.md`. After a pull request changes language.md:

```sh
python3 site/mirror.py --changed /mnt/project-files/rivet/language-mirror.md
# {"changed": ["Optional values and maps", "Planned / Values"], "gone": []}
python3 site/mirror.py > /tmp/sections.json   # every section as [key, markdown]
```

Find each changed section's blocks in the doc (a `search` read for a line of it gives each block's id and hash), replace them with the new markdown, guarded by that hash and the read's rev, (a new section goes after the one before it), then copy language.md over `language-mirror.md`. Links to the repository's files point at `main` on GitHub.

## Reading the comments

The owner comments on the doc's lines. Read them with the docs connector (`query` for comments on the doc); each open one is a form they don't like. Change the form (language.md, the games, the tests, with a decisions.md entry), or reply once with both versions of the same code if the form was better, then resolve it.
