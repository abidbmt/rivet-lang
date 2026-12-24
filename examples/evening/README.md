# The first evening

The smallest version of the big game (step 5 of the plan), in grey boxes: 37 people of one community, one side of them, in a valley of 1,500 by 600 metres. One officer, four squads of nine, each with a leader and a medic. Programs fill every seat a player doesn't take.

It is built in parts, and each is played before the next:

1. **The order.** Here now.
2. A man down: wounded, carried, treated, or dead for good.
3. Forty against a hundred.
4. A whole evening played by programs, a hundred times.

## The order

**M** opens your map. It is a sheet of paper: it doesn't show where you are, only what you can work out from what you see.

- **The officer** picks a squad, draws a way with the mouse, says "Go there" or "Hold this" and by when, and sends it. It has a question mark until the squad's leader understood.
- **The leader** finds the order on their own map. Nobody else is told: a leader of programs is followed by them, a leader of people has to talk. Four short reports go back by radio.
- **Everybody** marks their own map, and no one else ever sees that.

What a character knows is one `Paper`, sent to their player's machine alone, and it is gone with them. "Be medic" and the like, under the map, seat you elsewhere as somebody new.

## Files

| File | What it holds |
|---|---|
| [people.rivet](people.rivet) | Everybody of an evening, what each knows, and what a program's body is to do. The rules never touch a body, so that an evening can also be played in fast time |
| [orders.rivet](orders.rivet) | Who tells whom what |
| [officer.rivet](officer.rivet), [squads.rivet](squads.rivet) | What programs do as the officer, as a leader, and behind one |
| [evening.rivet](evening.rivet) | The evening as it is played, and what a player may ask of it |
| [bodies.rivet](bodies.rivet) | The bodies of the programs: a task done by the same hands a player has |
| [valley.rivet](valley.rivet), [farm.rivet](farm.rivet), [field.rivet](field.rivet) | The camp and five places, and the list of boxes they are |
| [ways.rivet](ways.rivet) | Where a man can stand, walk and hide, and the way from anywhere to anywhere |
| [map.rivet](map.rivet) | The map in a player's hands |
| [arms.rivet](arms.rivet) | The gun of whoever has no player, without the springs only a screen shows |
| [played.rivet](played.rivet) | The tests |

The rest is the farm's, copied: the soldier and how he walks, the gun, the bullets, the view, the sounds. What both keep goes to the framework later: `wire`, `walk`, `hold`, `body`, `rounds`, `field`'s boxes, `sounds`.

## Whose work is in it

The carbine, the hands, their clips and the sounds are the farm's: see [its list](../farm/README.md#whose-work-is-in-it).
