# Writing the docs

The [documentation](README.md) teaches Rivet to people; [agents.md](agents.md) is for an AI agent that writes a game. How Rivet itself is written is [style.md](style.md).

## What the owner asked of them

- **Nothing one can learn there goes away.** Text is cut only where the same thing is said twice, and only once its better place is there.
- **A form isn't finished until the docs show it,** with code that `cargo test` runs, the Luau it replaces, and what the compiler says to the usual slip. The same goes for each part of the framework, with something to play.
- **The page is never behind.** [site/README.md](../site/README.md) says when and how it is published.
- **A fact stands in one place,** with its date or a check that proves it. Elsewhere there is a link.
- **A trap of Roblox is told once, for every game:** who finds one adds it to [What Roblox doesn't tell you](guides/traps.md) in the same pull request, with a check that `tools/traps.py` can ask, or makes the build say it.

## How these pages are kept true

`compiler/tests/docs.rs` reads every page. A `rivet` code block is compiled; a block of what Rivet prints is checked against what it prints today. So when Rivet changes, a page that no longer holds fails `cargo test`, and is fixed in the same pull request. For writers:

- Every ```` ```rivet ```` block on a page adds to one program, the page's, which compiles at `-O0` and `-O1` with no warning but a name nothing uses. A block whose first line is `-- name.rivet` is that file of it; the rest is `main.rivet`.
- ```` ```rivet,new ```` starts a new program with that block.
- ```` ```rivet,fails ```` is a program on its own that must not compile; the ```` ```text ```` block after it is exactly what Rivet says. ```` ```rivet,warns ```` is the same for warnings.
- A ```` ```text ```` block right after a ```` ```rivet ```` block that starts `$ rivet run`, `$ rivet test` or `$ rivet check` is run, on the program as it stands, and must print the rest of the block.
- ```` ```luau,beside ```` right after a ```` ```rivet ```` block is the Luau a careful hand writes for it, and [the site](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5) shows the two side by side. On a page that runs its program with `$ rivet run`, that Luau runs too and must print what the Rivet beside it prints. Write the Luau you would be proud of, with today's Roblox calls: a bad version flatters Rivet and teaches nobody.
- [changed/](changed/README.md) has a file for each change to how Rivet looks, named by the UTC time it was written, `2026-12-24-1850-a-save-is-changed-wherever-its-player-is.md`: a `# ` title, the reason in a line or two, what was written before as ```` ```rivet,before ```` or ```` ```luau,before ````, and the new form as ```` ```rivet,new ````, a program that compiles alone. A pull request that changes a form adds its file, and touches no list. ```` ```rivet,piece ```` marks a new form that needs a file or package the page doesn't show, so nothing checks it but its layout.
- A guide says its own line in the list of [guides](guides/README.md), right under its title: its place among them (they go by tens, so a new one fits between two), the job it does, and Luau's way that it replaces.

  ```
  <!-- guide 125
  job: a storm that comes, wets the ground and goes
  luau: `Lighting` tweened on each client, each in its own weather
  -->
  ```

  `python3 tools/lists.py docs/guides` prints the list, and `docs/changed` what changed; the site shows both. The line of a README that ends with `<!-- list -->` gives its place to the list.
- ```` ```luau ```` blocks compile with Luau's own compiler. One whose first line is `-- place/ReplicatedStorage/Pets.luau` is that file of the game's `place/` folder, for the programs after it that `use` it.
- [language.md](../language.md) and [style.md](style.md) are searched more than they are read, so each sentence stands on a line of its own: `python3 tools/lines.py` puts it there, and `cargo test --test format` says when one is missing. A page shows the same either way.
- [What Roblox doesn't tell you](guides/traps.md) ends each entry with `Seen: ` and when it was last true. A `luau` block there that starts `-- Still true?` gives `true` while it is, and `python3 tools/traps.py` asks a real server. An entry of [What Rivet can't do yet](not-yet.md) has a `rivet,fails` sample, so the day Rivet can do it, `cargo test` says to take it out.
- Every block is in `rivet fmt`'s layout, and every link to a file goes to one that is there.
- The [commands' reference](reference/commands.md) has a section for each command `rivet` lists.

## What these pages take from the best

Each kind of page answers one kind of question, as the [Diátaxis](https://diataxis.fr) framework sorts them: the tour teaches, guides do a job, the reference states, and Coming from Luau explains. From the docs people praise most:

- **The Rust Book**: a tour that builds up in order, so each chapter needs only the ones before it, and ends in a project that uses all of it. Errors are shown in full, as the compiler prints them, and read.
- **The Go and Gleam tours**: one idea a section, a short sample for each, and every sample runs. On [Rivet's site](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5), each opens in the playground.
- **rustc's error index and Elm's errors**: an error says what is wrong in plain words and how to fix it; [Errors explained](errors.md) gives each one a sample that fails and its fix.
- **The Svelte tutorial**: a whole game at the end, in steps, so you see how the parts meet.
- **Luau's and Roblox's own docs**: the reference states facts in short entries, and the Roblox guides start from the job ("save a player's coins"), not the API.
