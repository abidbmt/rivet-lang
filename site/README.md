# The owner's pages

| What | Where | Made from |
|---|---|---|
| The docs, the playground and the games | the artifact "Rivet", https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5 (slug `5fdba332-5adb-448b-98bf-c0498aac7c36`) | `page/index.html`, `playground/` (the compiler as WebAssembly), `docs/`, language.md, the examples and `games/` |
| language.md, to comment on | the doc "Rivet's forms", https://claude.ai/artifact/CXCDFCKsL4fKLHNR8fPXNq (doc `5d4bbf59-432c-4fc0-8c41-ce735c29eeda`) | `mirror.py` over language.md |

## Is the page behind?

After a merge that touches `docs/`, language.md, `site/` or a small game, the thread that merged publishes the page. It is open to everybody and shows only what this public repository holds, so it needs no yes of the owner's, and nothing private goes onto it.

```sh
python3 site/page.py              # what changed since it was last published; it exits 1 when the page is behind
python3 site/page.py publish      # builds and checks main's newest green commit, and prints the calls that publish it: four minutes
python3 site/page.py published    # after them: writes down what is published now
```

On a machine that hasn't published before, first `rustup target add wasm32-unknown-unknown` in this repository, for the playground's compiler.

`publish` needs a checkout with nothing uncommitted, and comes back to its branch by itself. It takes the newest commit of main whose checks have passed, and names the changes to the docs that came after it. Then make the two calls it prints, `read_file` and `publish_files`: they are tools of the session's, which no script can call.

To see a change of your own before it lands:

```sh
python3 site/page.py build        # site/build/, from the files as they are here: a minute and a half
node site/check.js                # every link lands, every sample and small game compiles, a search finds: under a minute
```

Every file but index.html has its contents' hash in its name, `docs/docs-tour.1f0c9a2b7d.json`, and index.html says which it reads. So a publish adds files and never changes one, and a page that somebody has open goes on reading its own. The publish after it takes the old ones away. `/mnt/project-files/rivet/page.json` holds what is published, and what goes next.

## The page

One file, `page/index.html`, which `page.py` gives the list of pages and games. It reads the docs' markdown itself, a page at a time (`docs/<page>`), and all of them (`docs.json`) for the search. The compiler and the playground's editor load behind the page being read, so its text never waits for them.

Its addresses are plain names, which the artifact's address keeps: `#docs` (the start), `#docs-tour-01-first-script` (a page of the docs, its path without `.md`, `/` as `-`; a folder's README is the folder), `#docs-guides-players--the-leaderboard` (a heading on it, named as GitHub names it), `#docs-forms` (language.md), `#docs-reference-act` (framework/act.md), `#docs-reference-witness` (framework/witness.md), `#playground`, `#games`, `#fray` (a large game), `#fray-beside`, `#fray-mistakes`.

- **A `rivet` sample has "Try it"**, which opens the program the page has built up to that sample, by the rules `compiler/tests/docs.rs` builds it with, with the cursor on the sample. A sample that needs a package or a Luau module stays on the page, and so does a piece of language.md that isn't a program alone.
- **A `luau,beside` block stands beside its Rivet**, and under it on a phone.
- **The sidebar** has the pages in the order the READMEs link them (`doc_paths` in `page.py`), with the lists `tools/lists.py` makes filled in.

## A game's page

A large game has `games/<game>.md`, its key lines beside Luau and the slips Rivet catches in it; a small game that `examples/README.md` lists opens whole in the playground instead, and what it teaches is in the tour and the guides. `cargo test --test site` compiles each, cuts the lines each `beside` names out of its Rivet and the Luau Rivet writes for them (through the line map), applies each `slip` and checks it fails to compile, and makes `pages.json` of it, which `site/page.py build` keeps in `site/build/`. A line or a slip's text that the game no longer has fails the test.

~~~md
# Large game: The keep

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

## Mirroring language.md

The doc holds language.md as it was last mirrored; that copy is `/mnt/project-files/rivet/language-mirror.md`. After a pull request changes language.md:

```sh
python3 site/mirror.py --changed /mnt/project-files/rivet/language-mirror.md
# {"changed": ["Optional values and maps", "Planned / Values"], "gone": []}
diff /mnt/project-files/rivet/language-mirror.md language.md   # the sentences that changed: each has its own line
python3 site/mirror.py > /tmp/sections.json   # every section as [key, markdown]
```

Read Claude Docs' `guide`, `topic.editing`, before the first edit. A few changed sentences are quicker mended one by one than as whole sections. Otherwise find each changed section's blocks in the doc (a `search` read for a line of it gives each block's id and hash), replace them with the new markdown, guarded by that hash and the read's rev, (a new section goes after the one before it), then copy language.md over `language-mirror.md`. Links to the repository's files point at `main` on GitHub.

## Reading the comments

The owner comments on the doc's lines. Read them with the docs connector (`query` for comments on the doc); each open one is a form they don't like. Change the form (language.md, the games, the tests, with a file in [decisions/](../decisions/README.md)), or reply once with both versions of the same code if the form was better, then resolve it.
