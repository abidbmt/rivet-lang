# What Roblox doesn't say about a player's side

`players.luau` runs each player's client in a test. Where Roblox's own pages don't say what happens, it had to choose. Each line is a question for a real client, on the day one can be run: what to look at, and what `players.luau` does until then. A page that answers one ends it.

## The network

| Ask a real client | Until then |
|---|---|
| After a reliable call is lost, how long until it arrives? | One ping and two frames more |
| How far do delays differ from call to call on a usual connection? | By up to a fifth of the ping, each way |
| After a line that stopped for a moment, does what was held up arrive in one frame or in a few, and is any of it lost? | All of it in one frame (`--pause`) |
| A player leaves. Does a call they sent just before still run on the server, after `PlayerRemoving`? | No: what hasn't arrived is lost |
| A `CFrame` whose sides lean, or are 1e18 long, goes through a remote. How does it come? | As it is. One that only stretches comes with sides of one (the app, 31 December) |
| A new thing goes with a call that names it. Does it come, with streaming on, in the Workspace and in ReplicatedStorage? | It comes as nil. Studio said so 100 times of 100 (24 December). In the app a Folder in ReplicatedStorage came 60 times of 60, with streaming off (31 December) |

## What a client sees

| Ask a real client | Until then |
|---|---|
| Has the whole world arrived when a client's script starts, or can it start before the Workspace is there? | It is all there, and it arrives in one piece |
| With `StreamingEnabled`, which Rivet's places turn on, what does a client not have when it starts, and when does it lose it? | Nothing is left out |
| Does a client see another player's `PlayerGui` or `Backpack`? | No |
| How far from the server's is a client's `GetServerTimeNow()` in its first seconds? | It is the same |

## The player's own

| Ask a real client | Until then |
|---|---|
| A key is held while the menu opens or the window goes. Does an InputAction say `Released`? | Never asked. `UserInputService.InputEnded` comes when the window goes, and never comes when the menu opened, though `IsKeyDown` says no after that |
| A button is clicked twice. From which time between the two on is the second one number 0 again? | Half a second, as Windows counts. 0.15 s apart, it is number 1 |
| A client moves its own character: how soon and how often does the server hear it? | Never: the test moves the character, and a line in the report says so |
| Where does the default camera stand behind a character who hasn't moved the mouse? | 12.5 studs behind the root and 4 above it, looking at the head |
| How high is the top bar, and what is `ViewportDisplaySize`, on a computer's 1280 by 720 window? | 58 pixels, and `Medium` |
| And on a whole screen of 2560 by 1440? | `Large`: a screen that `fit()`s is drawn half as large again (the app, 2026-12-29) |

Asked already, of the real app on a computer (0.751, 31 December 2026; `tests/player/real.txt` has each answer, `tests/player/ask.py held` keeps ours the same, and `otherwise.txt` names what isn't):

- **A change and a call in the same frame come in either order:** of 60 calls sent right after a change, 15 came before it. An attribute does the same.
- **A call is heard after `PreRender` and before `PreAnimation`,** so what its handler moves shows in the next picture. Every event runs its newest handler first, `PreRender` and `OnClientEvent` too. What came before anybody listened goes to the first who does.
- **What the server destroys** fires `Destroying`, and its connections are cut. What it puts away where players don't see it only loses its parent, and its connections hold. Back again it is the same Instance, and as the server has it: what the client had set of it is gone.
- **A client's own value stays** when the server sets the one it had. It goes when the server set another one and the old one again, even in one frame.
- **A click:** `MouseButton1Down` and `InputBegan` (taken: true), then `MouseButton1Click`, `MouseButton1Up`, `Activated`, `InputEnded`.
- **`GetNetworkPing`** said 103 ms where a call and its answer took 112 to 134.

Asked already, of a real client (Studio 0.752, 1 and 105 ms ping, 2026-12-24): **an Instance sent by a remote in the moment it was made arrives as `nil`**, 100 times of 100, and so does one too far away to be streamed in. Sent as an `InstanceHandle`, alone or in a table beside a buffer, `Get()` had it as the handler ran, 300 times of 300; `Wait` gave one put into the Workspace a second later. One in ServerStorage, one destroyed at once and one 6,000 studs away never came. A handle takes the bytes of a plain Instance: 163 of either fit in one unreliable call.

Asked already, of Roblox 0.751 on a server (2026-12-24, `tests/standin/probe.luau`): `CFrame:Lerp` turns about one axis at an even speed, and the answers are in `probe.roblox`. Between two that face apart by half a turn, `learned.roblox` has which way round it goes.

Asked too, of Roblox 0.751.0.7511604 on a server of the test place (2026-12-24): **an event runs its handlers newest first**, the last one connected before the others. It is so for every event that could be asked about there:

- a frame's own event, `Heartbeat`, whose handlers run at once;
- the events a script causes, which run once the script waits or ends: a property's changed signal, `Changed`, an attribute's, `ChildAdded`, `ChildRemoved`, `AncestryChanged`, `Destroying`, a tag's added signal, an `IntValue`'s `Changed` and a tween's `Completed`. A BindableEvent fired twice runs them all for the first `Fire`, then all for the second. A `Wait` and a `Once` have their place among the others by when they began.

A handler cut by one before it in the same frame doesn't run, and one connected while an event runs hears the next. `task.defer`, and `task.delay`s due in the same frame, run in the order they were asked for, oldest first; a frame runs what was deferred, then `Heartbeat`, then what waited. `PreSimulation`, `PostSimulation`, `Stepped` and `PreAnimation` never fire in a Luau execution task, so theirs is a guess as `PreRender`'s is.
