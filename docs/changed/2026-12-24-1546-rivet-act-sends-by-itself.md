# `rivet.act` sends by itself

Each game wrote the remotes between its `host` and its `screen`, and most of them packed what went through. Now `host(rules)` is all: each player is told only what changed since what their machine holds, as fine as `@sent` says at the field. The farm's players get 7.3 KB a second instead of 26.4. `close` and `close_own` go too: a guess was near enough within four steps of `nearest`. And one `rules` serves both sides. [What is sent](../../framework/act.md#what-is-sent)

```rivet,before
client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})

client remote fn show(packet: Packet[NearSent, Nothing, Nothing]) {
    screen.hear(repacked(packet, near_heard, |own| own))
}

@latest
client remote fn show_newest(packet: Packet[NearSent, Nothing, Nothing]) {
    screen.hear_newest(repacked(packet, near_heard, |own| own))
}

let sleds = host(
    rules,
    |player, packet| show(player, repacked(packet, near_sent, |own| own)),
    |player, packet| show_newest(player, repacked(packet, near_sent, |own| own)),
)
```

```rivet,new
use rivet.act.{host, screen_of, Nothing, Rules, Step, Thing}

struct Near {
    @sent(nearest: 1 / 256)
    at: Vector3 = Vector3(0, 0, 0)
}

type Sled = Thing[Near, Nothing, Nothing, Nothing]

fn step(sled: Sled, _: Step[Near, Nothing, Nothing, Nothing, Nothing]) {
    sled.near.at += Vector3(0, 0, -1)
}

let rules = Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Nothing(), step: step)

client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})
let sleds = host(rules)
```
