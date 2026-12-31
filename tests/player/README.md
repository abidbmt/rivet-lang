# What only a player's side can say

A task on Roblox's server has no player, no screen, no keys and no falling parts. So this place asks by itself in the real app, and the same questions go to our own test player. What Roblox said stands in `real.txt` once it was asked.

| File | What it is |
|---|---|
| `client.luau` | The questions, in 24 groups: what is there at the start and what streams in, the order within a frame, handlers, a change beside an event, how long calls take, what a value becomes on its way, errors across a call, things that the server takes away, the screen, half turns, each class on both sides, falling, walking, `UIPageLayout`, prompts, sounds, letters in weights that nobody has asked, keys and mouse, 300 lists, the log, a death |
| `server.luau` | The half of them that needs a server |
| `kit.luau` | What both use: how a value is written down |
| `falling.luau` | 60 parts that fall, 120 frames, every bit of their speed and place |
| `ask.py` | Asks our own side (`here`), builds the place (`build`), puts it into the private place and waits for its answers (`go`), and lays both beside each other (`beside`) |

**The real app needs the owner's PC and account, so it waits for their yes, each time.** It takes 6 to 10 minutes. For the group `keys` a program on that PC follows the app's log: each line `ASKED KEY <step>` is one thing to press. Without it the group says that nobody presses, and the others go on.

- Each answer is one line, `question: answer`. The place writes each group into a data store as soon as it has it, so that nothing is lost when the app closes.
- How long something took, and how often, differs from run to run. Such answers are read, not compared. The rest is compared letter by letter.
- A group that stops or never ends says so as an answer. So does our own test player where it lacks something: that is the list of what to build next.
- The place is an empty one, without a game of ours, so that an answer isn't about a game.
