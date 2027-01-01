# What only a player's side can say

A task on Roblox's server has no player, no screen, no keys and no falling parts. So this place asks by itself in the real app, and the same questions go to our own test player. What Roblox said on 31 December 2026 (0.751, a screen of 2560 x 1440) stands in `real.txt`.

| File | What it is |
|---|---|
| `client.luau` | The questions, in 26 groups: what is there at the start and what streams in, what is welded and comes or moves, the order within a frame, handlers, a change beside an event, how long calls take, what a value becomes on its way, errors across a call, things that the server takes away, the screen, half turns, each class on both sides, falling, walking, `UIPageLayout`, prompts, sounds, letters in weights that nobody has asked, keys and mouse, 300 lists, the log, a death |
| `server.luau` | The half of them that needs a server |
| `kit.luau` | What both use: how a value is written down |
| `falling.luau` | 60 parts that fall, 120 frames, every bit of their speed and place |
| `ask.py` | Asks our own side (`here`), builds the place (`build`), puts it into the private place and waits for its answers (`go`), lays both beside each other (`beside`), stops when our side answers anything otherwise that `otherwise.txt` doesn't name (`held`, a second, one of the compiler's tests), and joins the rounds into `real.txt` without anything about whoever played (`told`) |
| `otherwise.txt` | What our side still answers otherwise, and why, as patterns. A line that fits nothing any more has to go |

**The real app needs the owner's PC and account, so it waits for their yes, each time.** It takes 6 to 10 minutes. For the group `keys` a program on that PC follows the app's log: each line `ASKED KEY <step>` is one thing to press. Without it the group says that nobody presses, and the others go on.

- Each answer is one line, `question: answer`. The place writes each group into a data store as soon as it has it, so that nothing is lost when the app closes.
- How long something took, and how often, differs from run to run. Such answers are read, not compared. The rest is compared letter by letter.
- A group that stops or never ends says so as an answer. So does our own test player where it lacks something: that is the list of what to build next.
- No program of a game of ours runs beside the questions, so that an answer isn't about a game. Things of the last game may still lie in the place.
- What a screen of that size says is compared with our own player on one as large. A number counts as the same when only its last digits differ.
- The place is built on whatever lies in our private place, so it switches on what it needs by itself (`CharacterAutoLoads`, streaming), and `ask.py` stops when a program of another game came along.
- **A key program moves the mouse with `SendInput`, never with `SetCursorPos`.** The app shows the pointer at the new place then, and hears neither the way nor a click there. Two rounds went without the mouse until that was found.
- The widths of letters go into `compiler/src/standin/letters.luau`, and 180 parts that fall wait until a game needs falling. Neither stands in `real.txt`.

## What came out

| Group | Roblox and we |
|---|---|
| Handlers, half turns, what was called before a handler was there | the same |
| 300 lists, thrown together at random | the same since 31 December. Before, 30 weren't: between two lines the gap is a share of the room across them, a line is never thinner than what isn't stretched in it, and things that fill their list without the gaps begin at its start |
| What a value becomes in a call, where in a frame a call is heard, the order of a click, what goes away and comes back, a player's own services | the same since 31 December, but for kinds of values that no game of ours uses |
| What hangs together on a player's side, and what streams | asked on 31 December, not built: `platform/roblox.md` says how it goes |
| The rest | `otherwise.txt` names each with its reason |
