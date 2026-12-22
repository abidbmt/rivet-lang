# Every command

`anvil` is one program for every job: making a game, building it, syncing it to Studio, testing, formatting, checking, packages, publishing and reading live errors. Run `anvil` alone for this list in short.

A `<project>` is a game's folder, the one holding `main.av`. Where a command takes `-O0` or `-O1`, `-O1` is the default and what a game is built with; `-O0` writes the Anvil as it is, and every test must give the same at both.

`anvil run`, `anvil test` and `anvil dev` run Luau, which they find through `$ANVIL_LUAU`, then beside `anvil`, then on the PATH. `anvil setup` puts it beside `anvil`.

## Starting

### `anvil setup`

Copies the running `anvil`, and the `luau` beside it, into `%LOCALAPPDATA%\Anvil\bin` on Windows or `~/.anvil/bin` elsewhere; puts that folder on your PATH on Windows, or says the line to add elsewhere; and installs the VS Code extension beside it, replacing an older one, when VS Code's `code` command is there; and puts Anvil's plugin in Studio's plugins folder, when Studio is installed. An `anvil` that is running is moved out of the way, so `setup` from a newer download replaces it. Run it from the unzipped `anvil-windows.zip` to install or to update. See [Get started](../start.md).

### `anvil update`

Downloads the newest build of `anvil`, made by CI from every merge to main and kept on the release [latest](https://github.com/abidbmt/rivet-lang/releases/tag/latest), and installs it with that build's own `anvil setup`: `anvil`, `luau`, the VS Code extension and the Studio plugin. It needs no sign-in; with `$GITHUB_TOKEN`, `$GH_TOKEN` or the GitHub CLI's login it asks GitHub as you, which GitHub limits less. When you already have the newest, it says so and changes nothing. When the new build changes how a form is written, `anvil fix` rewrites your game.

### `anvil --version`

Says which commit of main this `anvil` was built from:

```text
anvil, built from main at 7a935885bcd3
```

An `anvil` built by hand says `anvil, built here (not by CI)`.

### `anvil new <folder> [<start>]`

Makes a game to start from in `<folder>`, from one of four starting points:

| Start | What it is |
|---|---|
| `pad` | the default: a pad that changes colour as players step on it, and one test |
| `obby` | an obstacle course whose checkpoints are kept between visits |
| `round` | rounds: wait for players, count down, take the most coins; wins kept |
| `lobby` | a lobby and a match, two places of one game sharing code ([several places](project.md#several-places)) |

Beside the game it writes `anvil.toml`, naming the Anvil that made it, `.gitignore`, which leaves out `build/`, and `.github/workflows/anvil.yml`, which checks and tests the game on GitHub on every pull request and push to main: it installs Anvil, then runs `anvil fmt --check`, `anvil check` and `anvil test`. It needs no secret: Anvil's releases are public. `anvil new` writes over nothing.

## Working

### `anvil dev [<project>] [-O0|-O1]`

Builds the game and runs its tests, then again each time an `.av` file in it is saved. Leave it running while you work. Anvil's Studio plugin finds it on `127.0.0.1`, ports 34890 to 34894, and puts each build into the open place by itself, when that place is this game's (`anvil place` and `anvil dev` mark it); another place gets a Sync button. It puts the plugin in Studio's plugins folder if it isn't there, and makes `build/place.rbxl` if there is none. In a playtest, each build restarts the game where it runs, players kept: the parts, remotes and screens the last run made are taken out first. A build with a mistake writes nothing, so Studio keeps the last one that compiled. What the game keeps in `place/` comes back: a change made to it in Studio is written to its file ([a game's files](project.md#place)). For a Studio plugin, it puts each good build in Studio's plugins folder instead, named for the folder. The project is the current folder when none is given.

### `anvil play [<project>] [-O0|-O1]`

`anvil dev`, and Studio opened on the game's place with a playtest started once it has the build. A Studio already open on the place plays without a second one opening; with an `anvil dev` of the game already running, `anvil play` asks it to play. Studio's output follows in the terminal, `[server]` or `[client]` before each line, with each line of the game's Luau named by its Anvil line, `round.av:31`. VS Code's ▶ on an `.av` file and Neovim's `:AnvilPlay` run it.

### `anvil build <project> [-O0|-O1]`

Writes the project's `build/` folder: the Luau of each side and its line maps ([a game's files](project.md#build)). It rewrites only the files whose text changed. It writes `saves.lock` too, so a later build that loses a saved struct's saves says so ([saves.lock](project.md#saveslock)); every command that builds does.

### `anvil place <project> [-O0|-O1] [--template <place>] [--archive]`

Builds, then makes `build/place.rbxl`, a whole place to open in Studio, and `build/anvil.rbxm`, Anvil's folder alone. With `--template`, the place is that place file or Roblox Archive with Anvil's scripts put in and everything else kept. With `--archive`, or an archive as the template, the place is `build/place.rbx`, an archive. A Studio plugin builds into `build/plugin.rbxm`, a model to put in Studio's plugins folder. See [Shipping](../guides/shipping.md).

### `anvil check <project|file.av>`

Checks the game as a build does, writing nothing, and lists its errors, or, when it has none, its warnings: code that checks and is likely a mistake. It fails on either, so CI can run it.

```text
$ anvil check examples/arena
examples/arena: no errors, no warnings
```

### `anvil doc [<project>] [<name>]`

Lists the game's structs, enums and functions, file by file, each with the first sentence of its doc comment: the `--` lines right above it, or a comment at the end of its own line. With a name, it shows that one whole, with where it is. The name can be the game's own (`Purse`, `Purse.coins`, `pay`), Roblox's as Anvil types it (`Part`, `Part.Touched`, `math.floor`, `Vector3`, `Enum.Material`) or Anvil's (`list`, `list.sort`). With no game in the folder, it looks up Roblox's and Anvil's alone. The editor shows the same doc when you hover a name.

```anvil,new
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
$ anvil doc my-game
main.av
    saved struct Purse
        What a player keeps between visits.
    fn pay(player: Player, coins: int)
        Gives a player coins.
```

```text
$ anvil doc my-game pay
main.av:8
fn pay(player: Player, coins: int)

    Gives a player coins. Their purse may not have loaded yet, and then nothing happens.
```

```text
$ anvil doc my-game Part.Touched
BasePart.Touched: an event giving (otherPart: BasePart)
```

### `anvil explain [<code>]`

Prints the page for an error's code: what it means, code that gives it, and the fix, from [Errors explained](../errors.md). Every error starts with its code, as in `error[flow]`. With no code, it lists every code.

```text
$ anvil explain flow
## `flow`: `if`, loops, `break` and `return`

    fn pay(coins: int) {
        break
    }

    main.av:2:5: error[flow]: `break` needs a loop around it
      2 |     break
        |     ^^^^^

`break` and `continue` leave a loop, and `return` leaves a function or handler. `break rows` leaves the loop named `rows: for ...` around it, so the name must be on a loop the `break` is inside, in the same function. The same code covers an `if` that gives a value with no `else`, and a function whose last line gives no value though it says it gives one back.
```

### `anvil fmt [--check] <path>...`

Puts `.av` files, or every one in a folder, in Anvil's one layout: four spaces, the spacing set, and a blank line around each statement that takes more than one line. Comments and the line breaks you chose stay. With `--check`, it lists the files it would change, and fails if there are any. The editor runs it on every save.

### `anvil test <project|file.av> [-O0|-O1] [--coverage|--roblox [--next]] [--verbose]`

Runs the program's tests off Roblox, each on its own: those that need only Luau on Luau, and those that reach Roblox on Anvil's stand-in server. With `--coverage`, it lists the lines no test ran. With `--roblox`, the tests that reach Roblox run on a real server of the test place too, through Open Cloud, and fail where the stand-in and Roblox disagree; the last line names the Roblox they ran on. With `--verbose`, each test shows what it printed, and a test with players a second long or more the bytes the server sent each player; with `--roblox` it also lists the place's switches for changes Roblox rolls out. With `--next`, they run on the Roblox that is coming: every switch the test place leaves at `Default` turned on, and a test that fails there is run again with each switch on alone, to name the one it needs. It fails if any test fails. See [Testing](../guides/testing.md).

### `anvil story <project|file.av> [<name>] [-O0|-O1]`

Shows the program's `story` blocks on Anvil's stand-in server, or only the one named: each screen an Instance a line, with its name, text or image, place, size, and whether it is hidden. It fails if a story stops. `anvil test` shows each once too. See [language.md](../../language.md#stories).

### `anvil bench <project|file.av> [-O0|-O1] [--seconds <n>]`

Times the program's `bench` blocks off Roblox, each in a Luau of its own, twice: on Luau's interpreter, and with native code, as a Roblox server runs a function marked `@native`. Each way takes a second, or `--seconds`. A bench is written like a test, and `anvil test` runs each one once, so it never stops working unseen. See [language.md](../../language.md#benches).

### `anvil run <file.av> [-O0|-O1]`

Compiles one file and runs it on Luau's own runtime, off Roblox, printing what it prints, with errors named by Anvil line. For code that doesn't need Roblox, such as the tour's first chapters.

### `anvil repl`

Type Anvil and see what it gives, line by line: a value with its type, a `let` or `var` with its name. What was typed is kept, so later lines use earlier ones, and a block that isn't closed asks for more. It runs on Anvil's stand-in server, so Instances and `task` work as in a test. `:list`, `:drop`, `:clear`, `:save <file>`, `:quit`, `:help`.

### `anvil luau <file.av> [-O0|-O1]`

Prints the Luau Anvil writes for a file: the server's, then each player's client's.

### `anvil lsp`

Anvil's language server, on stdin and stdout, for an editor to start: errors as you type, colours, completion, go to definition, find every use, rename, hover and format. The VS Code extension starts it.

### `anvil debug`

Anvil's debugger, on stdin and stdout, for an editor to start (the Debug Adapter Protocol): a game's tests, off Roblox as `anvil test` runs them, stopped at breakpoints on Anvil lines, with the call stack in Anvil's functions and each name's value as Anvil writes it. Step Over, Into and Out go by Anvil lines. VS Code's F5 on an `.av` file starts it, and Neovim's nvim-dap.

## Packages

### `anvil add [<project>] <package> [as <name>]`

Adds a package to the game. `scope/name` is a Wally package, `pesde:scope/name` a pesde one, `anvil:scope/name` an Anvil one from the registry the game's `anvil.toml` names, `@1.2` after any of them a version; a folder or a git address (with `#tag` for a tag) is an Anvil package. The game's code then writes `use <name>`, by default the package's own name. `anvil.toml` names it and `anvil.lock` pins it. See [Packages and Luau](../guides/packages.md).

### `anvil remove [<project>] <name>`

Takes a package out of the game.

### `anvil outdated [<project>] [<name>...] [--update | --latest]`

Lists each package of the game that is behind: the version `anvil.lock` holds, the newest its requirement fits, and the latest; for a git package, commits and its newest version tag. A folder's package is never behind. `--update` moves each to what fits; `--latest` raises each requirement in `anvil.toml` to the latest first. Names pick packages; with none, every one. See [Keeping packages up to date](../guides/packages.md#keeping-packages-up-to-date).

## Moving to Anvil

### `anvil convert <luau game> <folder> [--keep <path>]...`

Turns a Luau game laid out for Rojo (`default.project.json` and its files, or a project file named instead, `game/build.project.json`), or a place file (`.rbxl` or `.rbxlx`), into a new Anvil game in `<folder>`: an `.av` file for each script and module. A file Anvil can't write yet stays Luau in the game's `place/` folder, and the Anvil uses it by its path, `use "@game/..."`; the command says why for each. `--keep ServerScriptService/Shop` keeps that one as Luau too; so does a module that Luau it keeps requires, and one no file requires by its path, which Luau finds another way, such as each child of a folder in a loop. A server script's `require` of a kept module, its value unused, is `use "@game/..."` alone. From a place file, everything else in the place is kept in `place/` as models, each child of a service a file, so the game builds into the same place. From a Rojo game, so are its models (`.model.json`, `.rbxm`, `.rbxmx`), settings (`init.meta.json`, `$properties`), empty folders, and a library that is a Rojo project of its own. Tests, stories and packages are left out, and named. Anvil's warnings on what it wrote come last, `by hand`: each names a form of Anvil's to rewrite a part in.

### `anvil fix <path>...`

Rewrites each form Anvil has changed as Anvil writes it now. When a form changes, the old one is an error that names the new one, and carries the fix that writes it: `anvil fix` makes those fixes, in a game's every file; in one file of a game, only there; in any other folder, in every game and file in it. A fix may change another file than its error's: `: Moves` goes where the asset struct is declared. Once the game checks, it makes each warning's fix that is sure too: a sort's `>=` becomes `>`, and a lerp written out `math.lerp(a, b, t)`. It prints each rewrite by file, line and column, then the errors left, as `anvil check` prints them, and fails if any are left. It makes no other fix: a near name for a typo is a guess, which only the editor offers, for you to pick.

## Live

### `anvil publish <project> <place id> [--live] [--restart] [-O0|-O1]`

Builds into the place as it is on Roblox and uploads it through Open Cloud, as a saved version. `--live` publishes it; `--restart` then moves players on older versions to it. The key is `$ROBLOX_API_KEY`. It keeps the build's line maps for `anvil errors`. It makes the game's products first, as `anvil products` does.

`anvil publish <package>`, given an Anvil package (a folder with `lib.av`) and no place, puts it in the Anvil registry its `anvil.toml` names, `[registry] anvil = "..."`, under its `[package]` `name` and `version`. See [Publishing an Anvil package](../guides/packages.md#publishing-an-anvil-package).

### `anvil products <project> <place id>`

Makes each `@product` the game declares in the place's game through Open Cloud, or changes the one there to match the code, and writes their ids into `products.lock`, where every build reads them. A product of the same name made by hand is taken up; one the code no longer declares is taken off sale. The key needs Developer Products read and write.

### `anvil errors <project> [<versions>]`

Lists the live errors of the last versions published from here, 3 unless given, from server and client logs, each Luau line named by the Anvil line it was built from.

### `anvil logs <project> [<versions>]`

Lists the live prints and warnings of the same versions, from the same logs: each kind once, by its template (a `print` or `warn` of a string with values keeps it on Roblox) or by its text, with how many, the latest values, and the Anvil line that writes it. Stops are left to `anvil errors`. See [live prints and warnings](../guides/shipping.md#live-prints-and-warnings-grouped).

### `anvil assets <project> <place id>`

Uploads each sound and image an asset struct names with `@file` that isn't on Roblox yet, or whose file changed, through Open Cloud, as the owner of the place's game, and keeps each id in `assets.lock`. `anvil publish` does it first. The key needs the Assets permission, Read and Write. See [animations, sounds and images](../guides/assets.md#sounds-and-images-from-the-games-files).

### `anvil data <project> <place id> <saved struct> <user id> [<field> = <value>] [--studio]`

Reads a player's save, as the game in that place keeps it, through a Luau execution task, and shows it as Anvil writes the struct, named by its name or by its old name, `@was`. With a field and a value, written in Anvil, changes that field, unless the player is in a server of the game, whose lock it honors; then it changes nothing and fails. With `--studio`, the save Studio's playtests keep, apart from live players'. See [saving](../guides/saving.md#a-players-save-from-the-command-line).

### `anvil profile <project|file.av> [<profile>] [-O0|-O1]`

Shows where the time went, by Anvil's names and lines: of a Script Profiler export (`.json`) from Studio, or of a `luau --profile` dump. With none, it runs the program off Roblox under `luau --profile`.

## For Anvil's own work

### `anvil standin <file.luau>`

Runs Luau on Anvil's stand-in server, as a Luau execution task runs on a real one. The tests use it; it is how the stand-in is held to Roblox's answers.

### `anvil tree <file.av>`

Prints the syntax tree, without places.

### `anvil tokens <file.av>`

Prints the tokens, one a line, by their names in [the grammar](../../compiler/grammar/anvil.y).
