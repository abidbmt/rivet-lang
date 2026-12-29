# Cheaters

<!-- guide 25
job: what a changed machine can send and read, what Rivet stops by itself, and the five things you decide
luau: checks by hand in every handler, and an anti-cheat script on the client
-->

A player's computer runs your client, and its owner can change it. A changed machine sends any call, with any values, whenever it likes. It also reads all that the server sends it, drawn or not. So there are two questions: what does the server do with what it hears, and what does it tell?

Rivet answers part of this for every game. Five questions are left that only you can answer.

## What Rivet stops by itself

| The machine | What comes of it |
|---|---|
| sends a value of another type, a NaN, a `Vector3` too long to measure, a case there isn't, a text of over 200 characters or a list of over 200 items | the call is dropped before your first line runs |
| calls more often than `@limit(per_second: 4)` says | the calls past it are dropped |
| calls a `server remote fn` that only your tests call | the live game doesn't have it |
| calls in another player's name | it can't: Roblox tells the server who called |
| changes a save or a `synced var` | it changes its own copy, and nobody else's |
| says where its player stands, how much life is left or who was hit, in a game with [`rivet.act`](at-once.md) | it can't: it sends keys, and the server works out the rest |
| says that its screen went on past a blow that was about to land, with `rivet.act` | a screen goes on by three steps in one at the most, so the blow lands |

`cargo run --example ways_in -- <game>`, in Rivet's own repository, lists each call and each key that a client can send a game, and what is checked of it.

## 1. Is it theirs?

An `int` is any int, and a `Vector3` is anywhere. That a value fits says nothing of whose unit it names, or whether the place is on the map. So ask that first, of everything that names a thing:

```rivet
struct Unit {
    owner: int
    to: Vector3? = nil
    later: [Vector3] = []
}

let units: [int: Unit] = [:]
let EDGE = 1000
let MOST_LATER = 20

@limit(per_second: 5, ids: 200)
server remote fn order(player: Player, ids: [int], to: Vector3, later: bool) {
    if math.abs(to.X) > EDGE or math.abs(to.Z) > EDGE {
        return
    }

    for id in ids {
        let unit = units[id] ?? continue

        if unit.owner != player.UserId {
            continue
        }

        if not later {
            unit.to = to
            unit.later = []
        } else if unit.later.len() < MOST_LATER {
            unit.later.push(to)
        }
    }
}
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Unit = { owner: number, to: Vector3?, later: { Vector3 } }

local units: { [number]: Unit } = {}
local EDGE = 1000
local MOST_LATER = 20

local orderRemote = Instance.new("RemoteEvent")
orderRemote.Name = "Order"
orderRemote.Parent = ReplicatedStorage

local calls: { [Player]: { at: number, count: number } } = {}

orderRemote.OnServerEvent:Connect(function(player, ids, to, later)
	local now = os.clock()
	local window = calls[player]

	if window == nil or now - window.at >= 1 then
		window = { at = now, count = 0 }
		calls[player] = window
	end

	window.count += 1

	if window.count > 5 then
		return
	end

	if type(ids) ~= "table" or #ids > 200 or typeof(to) ~= "Vector3" or type(later) ~= "boolean" then
		return
	end

	-- Written so that a NaN fails it too.
	if not (math.abs(to.X) <= EDGE and math.abs(to.Z) <= EDGE) then
		return
	end

	for i = 1, #ids do
		local id = ids[i]
		local unit = if type(id) == "number" then units[id] else nil

		if unit == nil or unit.owner ~= player.UserId then
			continue
		end

		if not later then
			unit.to = to
			unit.later = {}
		elseif #unit.later < MOST_LATER then
			table.insert(unit.later, to)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)
```

A test plays the cheat, since it can call the remote with anything:

```rivet
test("nobody orders another's units") {
    let ana = await join("Ana")
    let bo = await join("Bo")
    units[1] = Unit(owner: bo.UserId)
    order(ana, [1], Vector3(10, 0, 10), false)
    expect(units[1]!.to == nil)
    order(bo, [1], Vector3(10, 0, 10), false)
    expect(units[1]!.to != nil)
}
```

```text
$ rivet test my-game
ok    nobody orders another's units
1 test: 1 passed, 0 failed
```

**How near are they?** Where a Roblox character stands is no proof. Its physics run on its player's machine, [which says where it is](https://create.roblox.com/docs/physics/network-ownership), so a check of the distance stops only honest players. What moves by `rivet.act` stands where the server worked it out.

## 2. How often, and how much may wait?

Give every `server remote fn` a `per_second`. To choose it, take the dearest call there can be: in one of our games an order to 600 units took the server 6.5 ms, so a player with 20 calls a second could take an eighth of its time.

The limit counts calls, not what they leave behind. In the same game an order could wait for the one before it, and ten seconds of a machine's orders left 56,748 waiting. That is what `MOST_LATER` is for, above. Whatever a call adds to a list needs such a number.

## 3. What is each player told?

What reaches a machine can be read on it. A card in a `synced var` is every player's to see, whatever your screen draws. Tell one player what is one player's:

```rivet
client var mine: [string] = []

client remote fn dealt(cards: [string]) {
    mine = cards
}

fn deal(player: Player, cards: [string]) {
    dealt(player, cards)
}
```

The same goes for where the others are. In one of our games a machine knew of every enemy car on the map, and 57 of 60 looks were at one behind a hill. Since the server asks [what a hill hides](seeing.md), it knows of 3, all in sight. Who must be heard through a wall can't be hidden, so think of what a sound gives away.

## 4. How old may a shot be?

A player shoots at what their screen shows, which is a moment old, and `rivet.act` judges the shot by that moment. How late a machine really is can't be proved: it says so itself. One that says it is a second behind shoots at whoever stood in a door a second ago.

`oldest` says how far back you go along with it, in steps of a 60th of a second:

```rivet,new
use rivet.act.{Nothing, Press, Rules, Step, Thing}

struct Near {
    at: Vector3 = Vector3(0, 0, 0)
    facing: Vector3 = Vector3(0, 0, -1)
    down: bool = false
}

struct Hands {
    fire: Press = Press()
}

type Shooter = Thing[Near, Nothing, Nothing, Hands]
type Now = Step[Near, Nothing, Nothing, Hands, Nothing]

fn step(shooter: Shooter, at: Now) {
    if not shooter.hands.fire.take() {
        return
    }

    for other in at.things() {
        if other.id != shooter.id and shooter.near.facing.Dot((at.seen(other).near.at - shooter.near.at).Unit) > 0.999 {
            other.near.down = true
        }
    }
}

let rules = Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step, oldest: 18)
```

In our shooter somebody went down behind a wall fifty times, and we counted who was hit there all the same. Then a person fought 600 times against a bot, 200 ms away, with 5% of what may be lost lost:

| | Without `oldest` | `oldest: 18` |
|---|---|---|
| a machine that says it is far behind: hits behind the wall | 36, up to 1.03 s after | 16, up to 0.43 s after |
| a person, 100 ms away: hits behind the wall | 0 | 0 |
| a person, 200 ms away: fights won of 600 | 386 | 375 |

The 11 fights are within chance. To choose your own number, take the farthest player you want to be fair to, there and back, in steps, and add 6: their screen is that old. For 200 ms that is 12 and 6. We tried 12 as well, and there a careful shot from 200 ms needed two thirds more rounds.

**One who stops their own line** gains little. The server waits for their hands as for anybody's, up to 0.3 seconds. After a second of that in all it waits for a tenth of the time at most, and nobody is hit by what is longer ago than `oldest` for it. What stays: who holds back what they send, on purpose, for a third of a second, does those steps in a tenth. They are through a gap that takes 0.3 seconds in 0.1, and have fired three times 0.05 seconds after they are first seen, where an honest player needs 0.23. Once a second is used up they can do that every three seconds. Before, they stood in the gap for all to see. A swing can be seen for up to 0.3 seconds less, and `at.reach` gives who is struck their time ([A blow from outside](../../framework/act.md#a-blow-from-outside)).

Leave `oldest` out where a late shot does no harm, such as players together against the game's own enemies.

## 5. What does leaving cost?

Whoever pulls the plug must not do better than who stays. Two of our own games had this wrong.

**The loot.** Who dies in the crypt loses what they found on that visit. Who left the game first kept it. Now a save remembers which visit its player left, and what was found there goes, unless they are back before it ends:

```rivet,new
saved struct Purse {
    gold: int = 0
    found: int = 0
    left: string = ""
}

-- A name that no other visit has, on any server.
var visit = HttpService.GenerateGUID(false)

on Players.PlayerRemoving |player| {
    if let purse = Purse.of(player) {
        purse.left = visit
    }
}

on Purse.added |_, purse| {
    if purse.left != "" and purse.left != visit {
        purse.found = 0
    }

    purse.left = ""
}

fn end_visit(out: bool) {
    for player in Players.playing() {
        let purse = Purse.of(player) ?? continue

        if out {
            purse.gold += purse.found
        }

        purse.found = 0
    }

    visit = HttpService.GenerateGUID(false)
}
```

A server that crashes takes nothing from anybody: `left` is written only as a player leaves.

**The lost line.** A soldier whose player's line is lost can't be killed. So a machine stopped saying "still here" and played on, and ten shots in the head killed nobody. Now whoever's soldier still moves is here, whatever else their machine says. Silence may spare a player only while they can do nothing.

## What nobody can stop

A machine that aims sees what it is told, and presses the same keys as a person. In our shooter, 200 ms away, it won 563 of 600 fights against a bot, with one round each. Our stand-in for a person won 375, with thirteen rounds each.

What helps is to let it know less (question 3), and to have the rules ask for more than aim: a gun that takes time to come up, a round that takes time to fly. And a server can write down two numbers for each player: rounds for each hit, and the time from first sight to the hit. One quick shot is luck, and a hundred are not. Look at them yourself before anybody is sent away, since a very good player is rare as well.

## Keys for trying things

A remote made for yourself, such as one that gives you a sword, is in the live game too. (One that only your tests call isn't: Rivet leaves it out.) Let it do nothing outside Studio:

```rivet
@limit(per_second: 2)
server remote fn give_gold(player: Player) {
    if not RunService.IsStudio() {
        return
    }

    if let purse = Purse.of(player) {
        purse.gold += 100
    }
}
```

## Before a check goes in

A check that stops a cheat now and then stops an honest player with a bad line. Play it as they would, and count what it takes from them:

```text
rivet test my-game --ping 200 --loss 5
```

Rivet's own [cheats](../../tests/cheat/README.md) each stand beside an honest player for this reason, and [acting at once](../../framework/act.md) says more of what it takes from a client.
