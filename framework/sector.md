# One front over several servers

`use rivet.sector` keeps one war over many servers and evenings. The front is cut into sectors, such as towns. Each sector is one key of a data store, and one server at a time runs it. A change is an order. It counts once, whatever fails on the way.

Use it for what all servers share: who holds a town, what lies in its dump. What a single player owns is [saved](../docs/guides/saving.md) instead.

## A whole game

Three towns, two sides, and convoys between them. Any number of servers play it at once, and the next evening it is as it was left.

```rivet
-- A front of three towns, two sides, and supplies that move between them. Any number of servers play it
-- at once, and it is there again the next evening.

use rivet.note.{tell}
use rivet.sector.{At, Front}

enum Side {
    Red
    Blue
}

struct Town {
    side: Side
    supplies: int = 200
    hold: int = 100
}

enum Order {
    Convoy(side: Side, n: int, to: string)
    Arrive(side: Side, n: int)
    Home(n: int)
    Attack(by: Side, strength: int)
}

-- What each order does to a town. `false` refuses it, and nothing has changed.
fn obey(town: Town, order: Order, at: At[Order]) -> bool {
    match order {
        Convoy(side, n, to) => {
            if town.side != side or town.supplies < n {
                return false
            }

            town.supplies -= n
            at.send(to, .Arrive(side, n), back: .Home(n))
        }
        -- A convoy to a town that fell on the way turns round.
        Arrive(side, n) => {
            if town.side != side {
                return false
            }

            town.supplies += n
        }
        Home(n) => town.supplies += n
        Attack(by, strength) => {
            town.hold = math.min(town.hold + (if town.side == by { strength } else { -strength }), 100)

            if town.hold <= 0 {
                town.side = by
                town.hold = 50
            }
        }
    }

    true
}

let front = Front(
    name: "Valley",
    sectors: ["Mill": Town(side: .Red), "Ford": Town(side: .Red, supplies: 50), "Hill": Town(side: .Blue)],
    obey: obey,
)

let evening = Lifetime()
let MASTER = 1

player struct Soldier {
    side: Side = .Red
    town: string = "Ford"
}

fn stands(player: Player, side: Side, town: string) -> bool {
    let soldier = Soldier.of(player) ?? return false
    soldier.side == side and soldier.town == town
}

synced var towns: [string: Town] = [:]

for name in ["Mill", "Ford", "Hill"] {
    spawn {
        let town = await front.open(name)

        town.changed() until evening |now| {
            towns[name] = now
        }

        -- One server at a time fights over a town: every 5 seconds, whoever stands there counts.
        town.run() until evening |turn, life| {
            every(5) until life {
                for side in Side.cases {
                    let men = Players.playing().filter(|player| stands(player, side, name)).len()

                    if men > 0 {
                        await turn.order(.Attack(by: side, strength: men * 5))
                    }
                }
            }
        }
    }
}

@limit(per_second: 1)
server remote fn send_convoy(player: Player, from: string, to: string) {
    let soldier = Soldier.of(player) ?? return

    if towns[from] == nil or towns[to] == nil or from == to {
        return
    }

    let left = await (await front.open(from)).order(.Convoy(soldier.side, n: 50, to: to))
    tell(player, if left { "50 supplies are on their way to {to}" } else { "{from} can't send any" })
}

-- The game master gives a town to a side, and its log says so.
server remote fn give_town(player: Player, name: string, side: Side) {
    if player.UserId != MASTER or towns[name] == nil {
        return
    }

    let town = await front.open(name)

    await town.set("{player.Name} ({player.UserId})", "gave {name} to {side}", |now| {
        now.side = side
        now.hold = 100
    })
}

client {
    let me = Players.LocalPlayer ?? return
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Front", Parent: gui) {
        UIListLayout()

        for (name, town) in towns {
            let line = TextButton(
                Text: "{name}: {town.side}, {town.supplies} supplies, holds {town.hold}",
                Size: UDim2(0, 320, 0, 32),
            )

            on line.Activated {
                send_convoy(name, "Ford")
            }

            on line.MouseButton2Click {
                give_town(name, if town.side == .Red { .Blue } else { .Red })
            }
        }
    }
}
```

This is [tests/sector/front](../tests/sector/front/main.rivet), and it ran on two real servers.

## The front

| Part | What it is |
|---|---|
| `Front(name:, sectors:, obey:)` | makes the front, once on each server. `sectors` holds each sector as it starts, the first time |
| `obey(town, order, at)` | the game's rule: what each order does. `false` refuses the order, and what it changed is dropped |
| `rules: 2` | raise it by one in each update that changes what a sector keeps or what an order does. Servers on older rules then leave the sectors alone |
| `await front.open(name)` | one sector, as it is now and from now on |

`obey` may run again on a fresher town, so the compiler refuses one that changes anything but the town. What a player should see or hear belongs after the order's answer, or in `changed`.

| In `obey` | What it is |
|---|---|
| `at.sector`, `at.now` | the sector's name, and the time |
| `at.send(to, order, back: other)` | sends an order on to another sector. It arrives there exactly once. If it is refused there, `back` comes back here, once |

## A sector

| Part | What it is |
|---|---|
| `sector.now` | the sector as this server last knew it. It is frozen: only an order changes it |
| `await sector.order(order)` | `true` once the sector's key holds the change, `false` when it was refused. It waits as long as the data store is down |
| `sector.changed() until life \|town\| { }` | runs now, and again after each change |
| `sector.run() until life \|turn, life\| { }` | stands ready to run the sector. The lines run on one server at a time, and `life` ends with its turn |
| `await turn.order(order)` | counts only in that turn. A server that stood still and comes back is refused |
| `turn.n` | the turn's number, which only goes up |
| `await sector.set(by, why, \|town\| { })` | a game master's change, whoever runs the sector |
| `sector.log` | the last 100 of those: `at`, `by` and `text` |

The lines of `run` fight the battle. Any server may give orders, running or not. Use `turn.order` for what the battle itself decides, and `sector.order` for what a player asks.

## When something fails

| What happens | What the front does |
|---|---|
| a request fails, though it was done | the order is sent again, and counts once |
| a message is lost, doubled or late | an older one is ignored. A read every 30 seconds brings what was missed |
| a server closes | it gives its sectors back. Another runs them about 3 seconds later |
| a server crashes | another runs its sectors after 30 to 34 seconds |
| a server stands still for 90 seconds | another has taken over. What its old turn still orders is refused |
| data stores are down | orders wait. Turns end after 30 seconds, and start again when the stores are back |

A crash loses only orders that had no answer yet, about the last 3 seconds. An order that was answered `true` is never lost.

A convoy whose server crashed goes on when another server opens the town it left.

If the lines of `run` stop with an error, the server keeps the sector. Its battle stands still until that server ends.

## What a sector may hold

Numbers, text, `bool`, structs, lists, maps, enums, `Vector3`, `CFrame` and `Color3`.

- **No Instance or function.** The order stops with an error that names the field, and nothing has changed.
- **No value struct.** It comes back as a plain table that `==` doesn't know. Nothing warns of this.
- **No empty case of an enum whose other cases hold something,** such as `.Free` beside `.Held(by: Side)`. The order stops with an error. An enum whose cases are all empty is fine, and an order may be any case.

After the first evening, the sectors in the store are older than the game:

- A new field goes in the front's own struct (`Town`), with a default. A field deeper inside is not filled in.
- A new case of an enum goes at the end, since a case is kept by its place.

Keep a sector small. Each order writes all of it again. Up to about 900 characters it travels in the message itself, and other servers show it without a read.

## What it costs

Counted off Roblox for 20 sectors, in requests a minute of all servers together:

| 20 sectors | Servers | Reads | Writes | Messages received |
|---|---|---|---|---|
| only looked at | 4 | 161 | 0 | 0 |
| run, nothing happens | 1 | 116 | 116 | 0 |
| | 4 | 252 | 192 | 0 |
| | 10 | 513 | 300 | 0 |
| a battle in each, an order every 4 seconds | 4 | 300 | 300 | 800 |
| | 10 | 300 | 300 | 2,000 |
| the same, and every server orders in every sector every 8 seconds | 4 | 1,470 | 1,470 | 2,493 |
| | 10 | 4,323 | 4,323 | 14,212 |

Roblox's limits, read on 24 December 2026, a minute:

| | All servers together | One server |
|---|---|---|
| reads | 300 + 40 for each player | 60 + 40 for each player |
| writes | 300 + 20 for each player | 60 + 40 for each player |
| messages received | 400 + 200 for each server | |

So 20 sectors with a battle in each fit at 10 servers. Every server ordering everywhere doesn't: over the limit, orders wait longer and news comes by the reads. A server with one player may write 100 times a minute, so it can't run 20 sectors alone. Open and run the sectors your players are near, and call orders for what matters: a convoy, not a bullet.

Between evenings no server is up, and the front costs nothing.

## Trying it

In `rivet test` off Roblox, the front starts new each time. In Studio it has a store of its own, apart from the real war. Without access to data stores there, it lasts for that playtest and says so.

`rivet test --roblox` keeps the front in the test place's store, so give it a new name for each run.

The checks are in [tests/sector](../tests/sector/README.md).
