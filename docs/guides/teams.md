# Working in a team

<!-- guide 310
job: git, a check on each change, the map in Studio
luau: Team Create, Rojo, Selene and StyLua
-->

Two people change the same Roblox place, and one of them loses their work. A game in Rivet is a folder of text, so it goes in git like any other program: everyone has their own copy, changes meet in a pull request, and a check says if they fit. This guide sets that up, and says what goes wrong without it.

## Put the folder in git

`rivet new my-game` makes a folder that is ready for it. Its `.gitignore` leaves out `build/`, which every build writes again. All the rest belongs in git:

| | Why |
|---|---|
| `*.rivet` | the game |
| `place/` | the map and the models, as text where they are small enough |
| `rivet.toml`, `rivet.lock`, `packages/` | the same packages for everyone |
| `saves.lock` | the store each save is in. A renamed one is then an error, not a lost save |
| `products.lock` | the ids of what the game sells |

Someone new clones the folder and runs `rivet dev my-game`. They need nothing else from you: no place file by mail, and no list of plugins.

## Let a machine check each change

`rivet new` also writes `.github/workflows/rivet.yml`. On GitHub, every pull request is then checked by three commands. Run them yourself before you push:

```text
rivet fmt --check .
rivet check .
rivet test .
```

- **`fmt`** knows one layout for everybody. So nobody argues over it, and a pull request shows what changed and not who has which editor. `rivet fmt .` puts it right, and the editor does so when you save.
- **`check`** reads the whole game. Two changes that are each fine can break each other: you rename a function while somebody else calls it. Git sees no conflict there. `check` does.
- **`test`** runs what the others wrote down that must stay true.

Let nobody merge what is red. That one rule is worth more than any other on this page.

## The change that breaks someone else's code

You add a kind of weapon. A teammate wrote what each weapon sounds like, weeks ago, in a file you never opened:

```rivet,fails
enum Weapon {
    Rifle
    Pistol
    Bow
}

fn sound_of(weapon: Weapon) -> string {
    match weapon {
        Rifle => "crack"
        Pistol => "bang"
    }
}
```

```text
main.rivet:8:5: error[match]: this `match` misses `Bow`
  8 |     match weapon {
    |     ^^^^^^^^^^^^^^
   help: add `Bow => ...`, or `_ => ...` for the rest
```

You find out now, with the line, and not from a player with a silent bow. In Luau, `sounds[weapon]` is `nil`. So say what your code expects in its types: an `enum` and not a string, an `int?` where there may be none. It is how you tell a teammate something they can't overlook.

For a rule no type can say, write a test. Its name is what a teammate reads when they break it, so make it a sentence:

```rivet
struct Magazine {
    rounds: int = 30
}

fn refill(magazine: Magazine) {
    magazine.rounds = 30
}

test("a refill never gives more than 30, so a trade can't make rounds") {
    let magazine = Magazine(rounds: 12)
    refill(magazine)
    refill(magazine)
    expect(magazine.rounds == 30)
}
```

```luau,beside
type Magazine = { rounds: number }

local function refill(magazine: Magazine)
	magazine.rounds = 30
end

return function()
	it("never gives more than 30, so a trade can't make rounds", function()
		local magazine = { rounds = 12 }
		refill(magazine)
		refill(magazine)
		expect(magazine.rounds).to.equal(30)
	end)
end
```

## Stay out of each other's way

Git joins changes to different files by itself, and to different parts of one file. It asks you only when two people changed the same lines. So:

- **One job a file.** Who works on the gun is in `gun.rivet`, who works on the shop in `shop.rivet`: [A big game's files](big-games.md).
- **Numbers have a file of their own.** Someone who tunes the game changes `numbers.rivet` and nothing else.
- **Small pull requests, often.** A branch that is a day old meets few changes. One that is a month old meets them all.
- **One line, one thing.** Fields and cases each have their own line. Write a long list that way too, with a comma after its last value: whoever adds the next one then changes no line of yours.

## The map

Whoever builds in Studio doesn't have to leave it. What the game keeps of its world is in `place/`, a file for each model. While `rivet dev` runs, a change you make to one in Studio is written back to its file, and you commit it as code: [Built in Studio](../reference/project.md#place).

Small models are text, one property a line, so git can join two people's changes and a pull request shows that a door moved. A model over 2 MB is one binary file. Git can't join two versions of that: keep big things in several models, and agree who has which.

What changes the game but isn't code, such as how fast a spinner turns, can be a field on the part, set in Studio: [Tags and attributes](tags.md). Then a builder needs no programmer for it.

## The same Rivet for everyone

`rivet.toml` names the Rivet the game needs, or newer:

```toml
rivet = "0.2.14"
```

Someone with an older one is told so before any code is read, with the command that helps:

```text
this game needs Rivet 0.2.14 or newer, and this is Rivet 0.2.9: run `rivet update`
```

When a new Rivet writes a form another way, move the whole game in one pull request that does only that: `rivet update`, then `rivet fix .`, which rewrites every file, and then the three checks.

## With an AI agent

An agent is a teammate who types fast and has never played your game. The same things hold it: types, tests with a sentence for a name, and a check that must be green. Give it [For an AI agent](../agents.md) to read, and one job in one file at a time.

## Where to go next

- [A big game's files](big-games.md).
- [Shipping](shipping.md): publishing, and reading the live game's errors together.
- [Packages](packages.md): code that several of your games share.
