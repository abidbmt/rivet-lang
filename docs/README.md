# Rivet's documentation

Rivet is a language for Roblox games that compiles to Luau. These pages teach it, from installing it to shipping a whole game, and say exactly what each form and command does.

Rivet is private, and nothing in it is stable until its owner says it goes public. These pages change with it: every sample on them is compiled by `cargo test`, so a page never shows code that Rivet no longer reads.

## Where to start

- **New to Rivet?** [Get started](start.md): install it, make a game, and see it in Studio. Then take [the tour](tour/README.md).
- **You know Luau?** The tour and the guides put the Luau each form replaces beside it. [Coming from Luau](from-luau.md) has the most common ones on one page.
- **Building something specific?** The [guides](guides/README.md) take one job each: players, remotes, saving, screens, input, tests.
- **Looking something up?** The [reference](reference/README.md) has every form, every command and every file of a game.
- **Stuck on an error?** [Errors explained](errors.md) has the common ones: what each means and how to fix it.
- **Writing it well?** [The style guide](style.md) says how good Rivet reads.

## The pages

**[Get started](start.md)**: install, `rivet setup`, `rivet new`, `rivet dev`, your editor, and updating.

**[The tour](tour/README.md)**, from a first script to a whole game:

1. [A first script](tour/01-first-script.md)
2. [Values and types](tour/02-values.md)
3. [Functions](tour/03-functions.md)
4. [Control flow](tour/04-control-flow.md)
5. [Structs](tour/05-structs.md)
6. [Enums and match](tour/06-enums.md)
7. [Nil and optional values](tour/07-nil.md)
8. [Lists, maps, sets and tuples](tour/08-collections.md)
9. [Results and errors](tour/09-results.md)
10. [Instances](tour/10-instances.md)
11. [Events and waiting](tour/11-events.md)
12. [Server and client](tour/12-server-client.md)
13. [Files and packages](tour/13-files.md)
14. [Tests](tour/14-tests.md)
15. [A whole game](tour/15-a-whole-game.md)

**[Guides](guides/README.md)**: [players](guides/players.md), [remotes](guides/remotes.md), [state every client sees](guides/synced.md), [saving](guides/saving.md), [screens](guides/screens.md), [text for players](guides/text.md), [input](guides/input.md), [animations and sounds](guides/assets.md), [tags and attributes](guides/tags.md), [lifetimes and cleanup](guides/lifetimes.md), [many things at once](guides/entities.md), [testing](guides/testing.md), [packages and Luau](guides/packages.md), [shipping](guides/shipping.md).

**[Reference](reference/README.md)**: [every form](../language.md), [every command](reference/commands.md), [a game's files](reference/project.md).

**[Coming from Luau](from-luau.md)** and **[Errors explained](errors.md)**.

**[Rivet for coding agents](agents.md)**: one page an AI agent reads before writing Rivet, with the loop and the commands it uses as tools.

## How these pages are kept true

`compiler/tests/docs.rs` reads every page. A `rivet` code block is compiled; a block of what Rivet prints is checked against what it prints today. So when Rivet changes, a page that no longer holds fails `cargo test`, and is fixed in the same pull request. For writers:

- Every ```` ```rivet ```` block on a page adds to one program, the page's, which compiles at `-O0` and `-O1` with no warning but a name nothing uses. A block whose first line is `-- name.rivet` is that file of it; the rest is `main.rivet`.
- ```` ```rivet,new ```` starts a new program with that block.
- ```` ```rivet,fails ```` is a program on its own that must not compile; the ```` ```text ```` block after it is exactly what Rivet says. ```` ```rivet,warns ```` is the same for warnings.
- A ```` ```text ```` block right after a ```` ```rivet ```` block that starts `$ rivet run`, `$ rivet test` or `$ rivet check` is run, on the program as it stands, and must print the rest of the block.
- ```` ```luau,beside ```` right after a ```` ```rivet ```` block is the Luau a careful hand writes for it, and [the site](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5) shows the two side by side. On a page that runs its program with `$ rivet run`, that Luau runs too and must print what the Rivet beside it prints. Write the Luau you would be proud of, with today's Roblox calls: a bad version flatters Rivet and teaches nobody.
- ```` ```luau ```` blocks compile with Luau's own compiler. One whose first line is `-- place/ReplicatedStorage/Pets.luau` is that file of the game's `place/` folder, for the programs after it that `use` it.
- Every block is in `rivet fmt`'s layout, and every link to a file goes to one that is there.
- The [commands' reference](reference/commands.md) has a section for each command `rivet` lists.

## What these pages take from the best

Each kind of page answers one kind of question, as the [Diátaxis](https://diataxis.fr) framework sorts them: the tour teaches, guides do a job, the reference states, and Coming from Luau explains. From the docs people praise most:

- **The Rust Book**: a tour that builds up in order, so each chapter needs only the ones before it, and ends in a project that uses all of it. Errors are shown in full, as the compiler prints them, and read.
- **The Go and Gleam tours**: one idea a section, a short sample for each, and every sample runs. On [Rivet's site](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5), each opens in the playground.
- **rustc's error index and Elm's errors**: an error says what is wrong in plain words and how to fix it; [Errors explained](errors.md) gives each one a sample that fails and its fix.
- **The Svelte tutorial**: a whole game at the end, in steps, so you see how the parts meet.
- **Luau's and Roblox's own docs**: the reference states facts in short entries, and the Roblox guides start from the job ("save a player's coins"), not the API.
