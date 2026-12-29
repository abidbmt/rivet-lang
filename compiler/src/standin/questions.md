# What Roblox doesn't say about a player's side

`players.luau` runs each player's client in a test. Where Roblox's own pages don't say what happens, it had to choose. Each line is a question for a real client, on the day one can be run: what to look at, and what `players.luau` does until then. A page that answers one ends it.

## The network

| Ask a real client | Until then |
|---|---|
| A server sets a part's property, then fires a RemoteEvent. Can the event arrive first? And the other way round? | Either way round, once there is a ping. In the same frame, on a perfect network, the change comes first |
| After a reliable call is lost, how long until it arrives? | One ping and two frames more |
| How far do delays differ from call to call on a usual connection? | By up to a fifth of the ping, each way |
| After a line that stopped for a moment, does what was held up arrive in one frame or in a few, and is any of it lost? | All of it in one frame (`--pause`) |
| Is `Player:GetNetworkPing()` one way, or there and back? | There and back, in seconds: `--ping` as given |
| In which part of a frame does a client run a remote's handler, before or after `PreRender` and `Heartbeat`? | Before both |
| Several handlers hear `PreRender`, or a remote (`OnClientEvent`, and `OnServerEvent` on the server, which takes a client to fire): which runs first? | A guess: the newest, as for every event a server alone could be asked about |
| A RemoteEvent fires before the client connects: does the first handler get every call kept, or do all handlers? | The first to connect gets them |
| A player leaves. Does a call they sent just before still run on the server, after `PlayerRemoving`? | No: what hasn't arrived is lost |

## What a client sees

| Ask a real client | Until then |
|---|---|
| Has the whole world arrived when a client's script starts, or can it start before the Workspace is there? | It is all there, and it arrives in one piece |
| With `StreamingEnabled`, which Rivet's places turn on, what does a client not have when it starts, and when does it lose it? | Nothing is left out |
| The server destroys an Instance: does `Destroying` fire on the client, and are its connections cut? | Both |
| The server moves an Instance from the Workspace to ServerStorage: is it destroyed on the client, or only without a parent? | It has no parent, and a new copy comes if it returns |
| A client changed a property on its side, then the server sets the same one to what it was already: does the client's value stay? | It stays, since nothing changed on the server |
| Does a client see another player's `PlayerGui` or `Backpack`? | No |
| How far from the server's is a client's `GetServerTimeNow()` in its first seconds? | It is the same |

## The player's own

| Ask a real client | Until then |
|---|---|
| A client moves its own character: how soon and how often does the server hear it? | Never: the test moves the character, and a line in the report says so |
| Where does the default camera stand behind a character who hasn't moved the mouse? | 12.5 studs behind the root and 4 above it, looking at the head |
| How high is the top bar, and what is `ViewportDisplaySize`, on a computer's 1280 by 720 window? | 58 pixels, and `Medium` |
| And on a whole screen of 2560 by 1440? | `Large`: a screen that `fit()`s is drawn half as large again (the app, 2026-12-29) |
| `CFrame:Lerp` between two CFrames that face apart, half a turn: which way round? | A gap: the side stops |

Asked already, of a real client (Studio 0.752, 1 and 105 ms ping, 2026-12-24): **an Instance sent by a remote in the moment it was made arrives as `nil`**, 100 times of 100, and so does one too far away to be streamed in. Sent as an `InstanceHandle`, alone or in a table beside a buffer, `Get()` had it as the handler ran, 300 times of 300; `Wait` gave one put into the Workspace a second later. One in ServerStorage, one destroyed at once and one 6,000 studs away never came. A handle takes the bytes of a plain Instance: 163 of either fit in one unreliable call.

Asked already, of Roblox 0.751 on a server (2026-12-24, `tests/standin/probe.luau`): `CFrame:Lerp` turns about one axis at an even speed, and the answers are in `probe.roblox`.

Asked too, of Roblox 0.751.0.7511604 on a server of the test place (2026-12-24): **an event runs its handlers newest first**, the last one connected before the others. It is so for every event that could be asked about there:

- a frame's own event, `Heartbeat`, whose handlers run at once;
- the events a script causes, which run once the script waits or ends: a property's changed signal, `Changed`, an attribute's, `ChildAdded`, `ChildRemoved`, `AncestryChanged`, `Destroying`, a tag's added signal, an `IntValue`'s `Changed` and a tween's `Completed`. A BindableEvent fired twice runs them all for the first `Fire`, then all for the second. A `Wait` and a `Once` have their place among the others by when they began.

A handler cut by one before it in the same frame doesn't run, and one connected while an event runs hears the next. `task.defer`, and `task.delay`s due in the same frame, run in the order they were asked for, oldest first; a frame runs what was deferred, then `Heartbeat`, then what waited. `PreSimulation`, `PostSimulation`, `Stepped` and `PreAnimation` never fire in a Luau execution task, so theirs is a guess as `PreRender`'s is.
