# Every command

`rivet` is one program for every job: making a game, building it, syncing it to Studio, testing, formatting, checking, packages, publishing and reading live errors. Run `rivet` alone for this list in short.

A `<project>` is a game's folder, the one holding `main.rivet`. Where a command takes `-O0` or `-O1`, `-O1` is the default and what a game is built with; `-O0` writes the Rivet as it is, and every test must give the same at both.

`rivet run`, `rivet test` and `rivet dev` run Luau, which they find through `$RIVET_LUAU`, then beside `rivet`, then on the PATH. `rivet setup` puts it beside `rivet`.

## Starting

### `rivet setup`

Copies the running `rivet`, and the `luau` beside it, into `%LOCALAPPDATA%\Rivet\bin` on Windows or `~/.rivet/bin` elsewhere; puts that folder on your PATH on Windows, or says the line to add elsewhere; and installs the VS Code extension beside it, replacing an older one, when VS Code's `code` command is there; and puts Rivet's plugin in Studio's plugins folder, when Studio is installed. A `rivet` that is running is moved out of the way, so `setup` from a newer download replaces it. Run it from the unzipped `rivet-windows.zip` to install or to update. See [Get started](../start.md).

### `rivet update`

Downloads the newest build of `rivet`, made by CI from main once a day as a [numbered release](https://github.com/abidbmt/rivet-lang/releases/latest), and installs it with that build's own `rivet setup`: `rivet`, `luau`, the VS Code extension and the Studio plugin. It needs no sign-in; with `$GITHUB_TOKEN`, `$GH_TOKEN` or the GitHub CLI's login it asks GitHub as you, which GitHub limits less, and asks again without the login when GitHub refuses it. When it fails, it says the line that installs the newest Rivet without it. When you already have the newest, it says so and changes nothing. When the new build changes how a form is written, `rivet fix` rewrites your game.

### `rivet --version`

Says which commit of main this `rivet` was built from:

```text
rivet, built from main at 7a935885bcd3
```

A `rivet` built by hand says `rivet, built here (not by CI)`.

### `rivet new <folder> [<start>]`

Makes a game to start from in `<folder>`, from one of four starting points:

| Start | What it is |
|---|---|
| `pad` | the default: a pad that changes colour as players step on it, and one test |
| `obby` | an obstacle course whose checkpoints are kept between visits |
| `round` | rounds: wait for players, count down, take the most coins; wins kept |
| `lobby` | a lobby and a match, two places of one game sharing code ([several places](project.md#several-places)) |

Beside the game it writes `rivet.toml`, naming the Rivet that made it, `.gitignore`, which leaves out `build/`, and `.github/workflows/rivet.yml`, which checks and tests the game on GitHub on every pull request and push to main: it installs Rivet, then runs `rivet fmt --check`, `rivet check` and `rivet test`. It needs no secret: Rivet's releases are public. `rivet new` writes over nothing.

## Working

### `rivet dev [<project>] [-O0|-O1]`

Builds the game and runs its tests, then again each time a `.rivet` file in it is saved. Leave it running while you work. Rivet's Studio plugin finds it on `localhost`, ports 34890 to 34894, and puts each build into the open place by itself, when that place is this game's (`rivet place` and `rivet dev` mark it); another place gets a Sync button. It puts the plugin in Studio's plugins folder if it isn't there, and makes `build/place.rbxl` if there is none. In a playtest, a save that changes only numbers in top-level `let`s and fields' defaults goes into the running match, and the plugin's Numbers panel changes them with sliders ([Change a number while you play](../guides/tuning.md)). Any other build restarts the game where it runs, players kept, and says why: the parts, remotes and screens the last run made are taken out first. A new save ends the tests still running for the last one. A build with a mistake writes nothing, so Studio keeps the last one that compiled. What the game keeps in `place/` comes back: a change made to it in Studio is written to its file ([a game's files](project.md#place)). For a Studio plugin, it puts each good build in Studio's plugins folder instead, named for the folder. The project is the current folder when none is given.

### `rivet play [<project>] [-O0|-O1]`

`rivet dev`, and Studio opened on the game's place with a playtest started once it has the build. A Studio already open on the place plays without a second one opening; with a `rivet dev` of the game already running, `rivet play` asks it to play. Studio's output follows in the terminal, `[server]` or `[client]` before each line, with each line of the game's Luau named by its Rivet line, `round.rivet:31`. VS Code's ▶ on a `.rivet` file and Neovim's `:RivetPlay` run it.

### `rivet build <project> [-O0|-O1]`

Writes the project's `build/` folder: the Luau of each side and its line maps ([a game's files](project.md#build)). It rewrites only the files whose text changed. It writes `saves.lock` too, so a later build that loses a saved struct's saves says so ([saves.lock](project.md#saveslock)); every command that builds does.

### `rivet place <project> [-O0|-O1] [--template <place>] [--archive] [--sliders]`

Builds, and tells what [Roblox wouldn't](../guides/traps.md): a block or a mesh over 2,048 studs, two blocks with a face in one place, a shape that is inside out, leaves that flicker or are lit from behind. For the blocks it plays the game's first two seconds off Roblox. A game that takes over a second and a half to build is left to `rivet assets`, which looks however long it takes. Then it makes `build/place.rbxl`, a whole place to open in Studio, and `build/rivet.rbxm`, Rivet's folder alone. With `--template`, the place is that place file or Roblox Archive with Rivet's scripts put in and everything else kept. With `--archive`, or an archive as the template, the place is `build/place.rbx`, an archive. With `--sliders`, whoever plays it in Studio can turn the game's numbers with a panel of its own ([change a number while you play](../guides/tuning.md#in-a-place-you-give-someone)). A Studio plugin builds into `build/plugin.rbxm`, a model to put in Studio's plugins folder. See [Shipping](../guides/shipping.md).

### `rivet check <project|file.rivet>`

Checks the game as a build does, writing nothing, and lists its errors, or, when it has none, its warnings: code that checks and is likely a mistake. It fails on either, so CI can run it.

```text
$ rivet check examples/arena
examples/arena: no errors, no warnings
```

### `rivet doc [<project>] [--source] [<name>|<question>]`

Lists the game's structs, enums and functions, file by file, each with the first sentence of its doc comment: the `--` lines right above it, or a comment at the end of its own line. With a name, it shows that one as it was written, with where it is: its comment, its marks, and each field with its default and comment. It reads the text alone, so it answers in a game that has an error too.

| A name | is |
|---|---|
| `Purse`, `Purse.coins`, `pay`, `items` | the game's own, or one of its files |
| `rivet.melee`, `melee` | a part of Rivet's framework: what it is for, its smallest use, and what it gives, a line each |
| `rivet.melee.Paces`, `Paces`, `Fight.step` | a thing of the framework, whether the game uses it yet or not |
| `rivet` | every part of the framework |
| `docs/guides/swords.md` | a guide that a comment names, by its sections |
| `language.md`, `docs/style.md` | every form of Rivet, and which one to write for a job |
| `Part`, `Part.Touched`, `math.floor`, `Vector3`, `Enum.Material` | Roblox's, as Rivet types it |
| `list`, `list.sort`, `print` | Rivet's own |

With no game in the folder, it answers for all but the game's. The editor shows the same comment when you hover a name, and "go to definition" opens the framework's own file.

```rivet,new
-- What a player keeps between visits.
saved struct Purse {
    coins: int = 0    -- spent in the shop
}

-- Gives a player coins. Their purse may not have loaded yet,
-- and then nothing happens.
fn pay(player: Player, coins: int) {
    let purse = Purse.of(player) ?? return
    purse.coins += coins
}
```

```text
$ rivet doc my-game
main.rivet
    saved struct Purse
        What a player keeps between visits.
    fn pay(player: Player, coins: int)
        Gives a player coins.
```

```text
$ rivet doc my-game pay
main.rivet:8

-- Gives a player coins. Their purse may not have loaded yet,
-- and then nothing happens.
fn pay(player: Player, coins: int)
```

```text
$ rivet doc my-game rivet.random
rivet/random.rivet

A choice by chance: `pick(items, chance, roll)`.

    use rivet.random.{pick}

    struct Prize {
        name: string
        chance: number
    }

    let prizes = [Prize(name: "coin", chance: 9), Prize(name: "gem", chance: 1)]

    if let prize = pick(prizes, |prize| prize.chance, math.random()) {
        print(prize.name)
    }

fn pick[T](items: [T], chance: fn(T) -> number, roll: number) -> T? -- One of `items`, each as likely as its `chance` says, from a roll between 0 and 1: `math.random()` in a game, a number in a test.

`rivet doc rivet.random.<name>` shows one whole, and `rivet doc --source rivet.random` the code.
```

```text
$ rivet doc my-game Part.Touched
BasePart.Touched: an event giving (otherPart: BasePart)
```

`--source` shows the code: `rivet doc --source rivet.random.pick` a function, `rivet doc --source rivet.random` the whole file.

```text
$ rivet doc my-game --source rivet.random.pick
rivet/random.rivet:18, `use rivet.random.{pick}`

-- One of `items`, each as likely as its `chance` says, from a roll between 0 and 1: `math.random()`
-- in a game, a number in a test. `nil` only for an empty list.
pub fn pick[T](items: [T], chance: fn(T) -> number, roll: number) -> T? {
    var all = 0.0

    for item in items {
        all += chance(item)
    }

    var left = roll * all

    for item in items {
        left -= chance(item)

        if left < 0 {
            return item
        }
    }

    if items.len() == 0 {
        return nil
    }

    items[items.len()]
}
```

Words that name nothing are a question, and the answer is the parts, the things in them, and the sections of the guides and of Rivet's forms that say the most of those words: `rivet doc "throw a stone"`, `rivet doc how fast one walks`. A name that is nearly right is answered as the one it is near.

### `rivet uses [<project>] <name>`

Lists every place the game uses a name, one a line: a function (`pay`), a type (`Purse`), a field (`Purse.coins`), a case (`Tool.Bow`) or a top-level `let`. For a case it also lists each `_` and each `else` that takes the case without naming it, and for an enum, those that would take a case added now. Run it before and after you add a case. The editor shows the same when you hover a case, and in "find all references".

```rivet,new
enum Verb {
    Go
    Hold
}

fn word(verb: Verb) -> string {
    match verb {
        Go => "go"
        Hold => "hold"
    }
}

fn urgent(verb: Verb) -> bool {
    if verb == .Go { true } else { false }
}

print("{word(.Go)} {urgent(.Hold)}")
```

```text
$ rivet uses my-game Verb
enum Verb, main.rivet:1:6

Named at 2 places:
  main.rivet:6:15   fn word(verb: Verb) -> string {
  main.rivet:13:17  fn urgent(verb: Verb) -> bool {

A new case would be taken without a word at 1 place:
  main.rivet:14:33  `else` of `if verb == .Go`
```

`word` isn't in the list, since it names each case: once a case is added, `rivet check` says that it misses it. The first such error also says how many places take the new case without naming it. So does the warning about a case that nothing makes yet.

### `rivet explain [<code>]`

Prints the page for an error's code: what it means, code that gives it, and the fix, from [Errors explained](../errors.md). Every error starts with its code, as in `error[flow]`. With no code, it lists every code.

```text
$ rivet explain flow
## `flow`: `if`, loops, `break` and `return`

    fn pay(coins: int) {
        break
    }

    main.rivet:2:5: error[flow]: `break` needs a loop around it
      2 |     break
        |     ^^^^^

`break` and `continue` leave a loop, and `return` leaves a function or handler. `break rows` leaves the loop named `rows: for ...` around it, so the name must be on a loop the `break` is inside, in the same function. The same code covers an `if` that gives a value with no `else`, and a function whose last line gives no value though it says it gives one back.
```

### `rivet fmt [--check] <path>...`

Puts `.rivet` files, or every one in a folder, in Rivet's one layout: four spaces, the spacing set, and a blank line around each statement that takes more than one line. Comments and the line breaks you chose stay. With `--check`, it lists the files it would change, and fails if there are any. The editor runs it on every save.

### `rivet test <project|file.rivet> [-O0|-O1] [--only <words|file.rivet>] [--verbose] [--coverage|--roblox [--next|--switches]] [--ping <ms>] [--loss <%>] [--pause <ms>]`

Runs the program's tests off Roblox, each on its own: those that need only Luau on Luau, and those that reach Roblox on Rivet's stand-in server. With `--only "a cart"`, it runs the tests with those words in their name, and with `--only battle.rivet`, that file's. Each player who joins a test has the client's program run for them; `--ping 150 --loss 2` puts them 150 ms from the server, there and back, with 2% of what is sent lost, and `--pause 300` stops their line for 300 ms (at most 4,000) every 5 to 15 seconds. With `--coverage`, it lists the game's lines no test ran, on the server and on the players' sides. With `--roblox`, the tests that reach Roblox run on a real server of the test place too, through Open Cloud, and fail where the stand-in and Roblox disagree; the last line names the Roblox they ran on. With `--verbose`, each test shows what it printed, and a test with players a second long or more the bytes the server sent each player, and how often `--pause` stopped their line; with `--roblox` it also lists the place's switches for changes Roblox rolls out. With `--next`, they run on the Roblox that is coming: every switch the test place leaves at `Default` turned on, and a test that fails there is run again with each switch on alone, to name the one it needs. With `--switches`, they run in eight places, in which each two of the place's settings are both on, both off and one of each at least once, and a test that fails in some of them names the settings that it fails with. It fails if any test fails. See [Testing](../guides/testing.md).

### `rivet story <project|file.rivet> [<name>] [--pictures <folder>] [-O0|-O1]`

Shows the program's `story` blocks on Rivet's stand-in server, or only the one named: each screen an Instance a line, with its name, text or image, place, size, and whether it is hidden, and of a long run of bare Frames the first eight. Then it says what is wrong with it on a phone held either way, a tablet, a computer and a TV, as it is and with the largest text and longer words: words cut off, a button too small for a finger, or one a gamepad can't get to. With `--pictures`, it draws each on every one into that folder, and `index.html` there shows them all. It fails if a story stops or a screen is wrong. `rivet test` shows each once too. See [language.md](../../language.md#stories).

### `rivet bench <project|file.rivet> [-O0|-O1] [--only <words|file.rivet>] [--seconds <n>]`

Times the program's `bench` blocks off Roblox, each in a Luau of its own, twice: on Luau's interpreter, and with native code, as a Roblox server runs a function marked `@native`. Each way takes a second, or `--seconds`. `--only` picks benches as `rivet test` does tests. A bench is written like a test, and `rivet test` runs each one once, so it never stops working unseen. See [language.md](../../language.md#benches).

### `rivet run <file.rivet> [-O0|-O1]`

Compiles one file and runs it on Luau's own runtime, off Roblox, printing what it prints, with errors named by Rivet line. For code that doesn't need Roblox, such as the tour's first chapters.

### `rivet repl`

Type Rivet and see what it gives, line by line: a value with its type, a `let` or `var` with its name. What was typed is kept, so later lines use earlier ones, and a block that isn't closed asks for more. It runs on Rivet's stand-in server, so Instances and `task` work as in a test. `:list`, `:drop`, `:clear`, `:save <file>`, `:quit`, `:help`.

### `rivet luau <file.rivet> [-O0|-O1]`

Prints the Luau Rivet writes for a file: the server's, then each player's client's.

### `rivet lsp`

Rivet's language server, on stdin and stdout, for an editor to start: errors as you type, colours, completion, go to definition, find every use, rename, hover and format. The VS Code extension starts it.

### `rivet debug`

Rivet's debugger, on stdin and stdout, for an editor to start (the Debug Adapter Protocol): a game's tests, off Roblox as `rivet test` runs them, stopped at breakpoints on Rivet lines, with the call stack in Rivet's functions and each name's value as Rivet writes it. Step Over, Into and Out go by Rivet lines. VS Code's F5 on a `.rivet` file starts it, and Neovim's nvim-dap.

## Packages

### `rivet add [<project>] <package> [as <name>]`

Adds a package to the game. `scope/name` is a Wally package, `pesde:scope/name` a pesde one, `rivet:scope/name` a Rivet one from the registry the game's `rivet.toml` names, `@1.2` after any of them a version; a folder or a git address (with `#tag` for a tag) is a Rivet package. The game's code then writes `use <name>`, by default the package's own name. `rivet.toml` names it and `rivet.lock` pins it. See [Packages and Luau](../guides/packages.md).

### `rivet remove [<project>] <name>`

Takes a package out of the game.

### `rivet outdated [<project>] [<name>...] [--update | --latest]`

Lists each package of the game that is behind: the version `rivet.lock` holds, the newest its requirement fits, and the latest; for a git package, commits and its newest version tag. A folder's package is never behind. `--update` moves each to what fits; `--latest` raises each requirement in `rivet.toml` to the latest first. Names pick packages; with none, every one. See [Keeping packages up to date](../guides/packages.md#keeping-packages-up-to-date).

## Moving to Rivet

### `rivet convert <luau game> <folder> [--keep <path>]...`

Turns a Luau game laid out for Rojo (`default.project.json` and its files, or a project file named instead, `game/build.project.json`), or a place file (`.rbxl` or `.rbxlx`), into a new Rivet game in `<folder>`: a `.rivet` file for each script and module. A file Rivet can't write yet stays Luau in the game's `place/` folder, and the Rivet uses it by its path, `use "@game/..."`; the command says why for each. `--keep ServerScriptService/Shop` keeps that one as Luau too; so does a module that Luau it keeps requires, and one no file requires by its path, which Luau finds another way, such as each child of a folder in a loop. A server script's `require` of a kept module, its value unused, is `use "@game/..."` alone. From a place file, everything else in the place is kept in `place/` as models, each child of a service a file, so the game builds into the same place. From a Rojo game, so are its models (`.model.json`, `.rbxm`, `.rbxmx`), settings (`init.meta.json`, `$properties`), empty folders, and a library that is a Rojo project of its own. Tests, stories and packages are left out, and named. Rivet's warnings on what it wrote come last, `by hand`: each names a form of Rivet's to rewrite a part in.

### `rivet fix <path>...`

Rewrites each form Rivet has changed as Rivet writes it now. When a form changes, the old one is an error that names the new one, and carries the fix that writes it: `rivet fix` makes those fixes, in a game's every file; in one file of a game, only there; in any other folder, in every game and file in it. A fix may change another file than its error's: `: Moves` goes where the asset struct is declared. What another language writes and Rivet writes in one way it rewrites too, a file that can't be read yet included: `!ready` becomes `not ready`, `a ~= b` becomes `a != b`, and `part:Destroy()` becomes `part.Destroy()`. Once the game checks, it makes each warning's fix that is sure too: a sort's `>=` becomes `>`, and a lerp written out `math.lerp(a, b, t)`. It prints each rewrite by file, line and column, then the errors left, as `rivet check` prints them, and fails if any are left. It makes no other fix: a near name for a typo is a guess, which only the editor offers, for you to pick.

## Live

### `rivet publish <project> <place id> [--live] [--restart] [-O0|-O1]`

Builds into the place as it is on Roblox and uploads it through Open Cloud, as a saved version. `--live` publishes it; `--restart` then moves players on older versions to it. The key is `$ROBLOX_API_KEY`. It keeps the build's line maps for `rivet errors`. It makes the game's products first, as `rivet products` does.

`rivet publish <package>`, given a Rivet package (a folder with `lib.rivet`) and no place, puts it in the Rivet registry its `rivet.toml` names, `[registry] rivet = "..."`, under its `[package]` `name` and `version`. See [Publishing a Rivet package](../guides/packages.md#publishing-a-rivet-package).

### `rivet products <project> <place id>`

Makes each `@product` the game declares in the place's game through Open Cloud, or changes the one there to match the code, and writes their ids into `products.lock`, where every build reads them. A product of the same name made by hand is taken up; one the code no longer declares is taken off sale. The key needs Developer Products read and write.

### `rivet errors <project> [<versions>]`

Lists the live errors of the last versions published from here, 3 unless given, from server and client logs, each Luau line named by the Rivet line it was built from. Before them, each server of the version that crashed or ran out of memory, with its crash dump when the key has `universe.crash-dump:read`. See [live errors](../guides/shipping.md#live-errors-by-rivet-line).

### `rivet logs <project> [<versions>]`

Lists the live prints and warnings of the same versions, from the same logs: each kind once, by its template (a `print` or `warn` of a string with values keeps it on Roblox) or by its text, with how many, the latest values, and the Rivet line that writes it. Stops are left to `rivet errors`. See [live prints and warnings](../guides/shipping.md#live-prints-and-warnings-grouped).

### `rivet assets <project> [<place id> | --look | --seen <word> | --check]`

Without a place id, lists each file an asset struct names with `@file`: a model's triangles, the memory its pictures take on a phone, whose it is, and whether it is on Roblox as it is now. Then the pictures together and the fullest view of the place, beside the game's limits, and the lines `credits.toml` still needs, and what [Roblox wouldn't tell](../guides/traps.md) of its shapes and blocks. It asks nothing of the network. See [whose it is, and what it costs](../guides/assets.md#whose-it-is-and-what-it-costs).

With one, uploads each file an asset struct names with `@file` that isn't on Roblox yet, or changed since, through Open Cloud, as the owner of the place's game, and keeps each id in `assets.lock`. Nothing goes up while a file has no credit in `credits.toml`, while nobody has looked at one of its pictures, or while Roblox refuses one. What Roblox still looks at is asked again the next time. Beside a model's `.glb` it keeps what Roblox made of it, `carbine.glb.rbxm`, which every build reads. When the game has a limit on triangles, it also counts those of the meshes `place/` holds. Last, it makes the [texture pack](../guides/assets.md#the-pictures-of-a-material) of each material that has none. `rivet publish` does all of it first. The key needs the Assets permission, Read and Write, and for a model Luau execution, Write. See [models, animations, sounds and images](../guides/assets.md#sounds-and-images-from-the-games-files).

With `--look`, lays out each picture that would go up and that nobody has looked at, also those inside a `.glb`, on a page with a word at its end; with `--seen` and that word, writes them into `assets.seen`. Both ask nothing of the network. See [look before it goes up](../guides/assets.md#look-before-it-goes-up).

With `--check`, asks Roblox again about every file that the game and its packages from folders name, and fails when one is refused. A package that `rivet add` fetched is its maker's to ask about. See [what Roblox says of them](../guides/assets.md#what-roblox-says-of-them).

### `rivet data <project> <place id> <saved struct> <user id> [<field> = <value>] [--studio]`

Reads a player's save, as the game in that place keeps it, through a Luau execution task, and shows it as Rivet writes the struct, named by its name or by its old name, `@was`. With a field and a value, written in Rivet, changes that field, unless the player is in a server of the game, whose lock it honors; then it changes nothing and fails. With `--studio`, the save Studio's playtests keep, apart from live players'. See [saving](../guides/saving.md#a-players-save-from-the-command-line).

### `rivet profile <project|file.rivet> [<profile>] [-O0|-O1]`

Shows where the time went, by Rivet's names and lines: of a Script Profiler export (`.json`) from Studio, or of a `luau --profile` dump. With none, it runs the program off Roblox under `luau --profile`.

## For Rivet's own work

### `rivet standin <file.luau>`

Runs Luau on Rivet's stand-in server, as a Luau execution task runs on a real one. The tests use it; it is how the stand-in is held to Roblox's answers.

### `rivet tree <file.rivet>`

Prints the syntax tree, without places.

### `rivet tokens <file.rivet>`

Prints the tokens, one a line, by their names in [the grammar](../../compiler/grammar/rivet.y).
