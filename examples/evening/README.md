# The first evening

The smallest version of the big game (step 5 of the plan), in grey boxes: 37 people of one community, one side of them, in a valley of 1,500 by 600 metres. One officer, four squads of nine, each with a leader and a medic. Programs fill every seat a player doesn't take.

It is built in parts, and each is played before the next:

1. **The order.** Here now.
2. **A man down.** Here now: wounded, carried, treated, or dead for good.
3. Forty against a hundred.
4. A whole evening played by programs, a hundred times.

## The order

**M** opens your map. It is a sheet of paper: it doesn't show where you are, only what you can work out from what you see.

- **The officer** picks a squad, draws a way with the mouse, says "Go there" or "Hold this" and by when, and sends it. It has a question mark until the squad's leader understood.
- **The leader** finds the order on their own map. Nobody else is told: a leader of programs is followed by them, a leader of people has to talk. Four short reports go back by radio.
- **Everybody** marks their own map, and no one else ever sees that.

What a character knows is one `Paper`, sent to their player's machine alone, and it is gone with them. "Be medic" and the like, under the map, trade your place with a program's, for trying each part.

## A man down

| He is | He can | It ends |
|---|---|---|
| Wounded, 5 minutes | limp, and shoot | a medic: fit. Another hit, or no help: down |
| Down, 3 minutes | look around | a medic: wounded. No help: dead |
| Dead | nothing | for good |

- **F** is the hand's key: a medic treats whoever lies near (10 to 12 seconds, both stay where they are), and anybody gets on the truck or off it. **G** lifts somebody who can't walk onto the shoulders, lays them down, or puts them on the truck. Whoever is carried bleeds half as fast.
- **The truck** waits at the camp. It leaves 45 seconds after the first got in, or full, drives along the road to where the squad is, and comes back for the next, or with the wounded for the doctor.
- **The next in line** leads at once, and knows none of the orders. They ask the officer for them.
- **The dead player** sees black, a name, a place and a cause, and is a recruit at the camp 15 seconds later, with another name and an empty map.
- Whoever leaves the game leaves their body in it until its clock has ended. The rules and the records are the ones tried 6,000 times in the trial of a life.

## Files

| File | What it holds |
|---|---|
| [people.rivet](people.rivet) | Everybody of an evening, what each knows, and what a program's body is to do. The rules never touch a body, so that an evening can also be played in fast time |
| [orders.rivet](orders.rivet) | Who tells whom what |
| [officer.rivet](officer.rivet), [squads.rivet](squads.rivet) | What programs do as the officer, as a leader, and behind one |
| [evening.rivet](evening.rivet) | The evening as it is played, and what a player may ask of it |
| [care.rivet](care.rivet) | What becomes of somebody who is hit, and what others may do for them |
| [carers.rivet](carers.rivet) | What programs do for them, and when the truck drives |
| [truck.rivet](truck.rivet), [evening_clock.rivet](evening_clock.rivet) | Where the truck is, which follows from when it left: nobody has to be told of it as it drives |
| [near_me.rivet](near_me.rivet), [death.rivet](death.rivet) | What a player can do for whoever lies near, and what they see at the end |
| [kept.rivet](kept.rivet) | The only file that knows how a player's life is kept. Behind it, from the trial: [life.rivet](life.rivet), [keeper.rivet](keeper.rivet), [papers.rivet](papers.rivet), [shelf.rivet](shelf.rivet), [rolls.rivet](rolls.rivet) |
| [bodies.rivet](bodies.rivet) | The bodies of the programs: a task done by the same hands a player has |
| [valley.rivet](valley.rivet), [farm.rivet](farm.rivet), [field.rivet](field.rivet) | The camp and five places, and the list of boxes they are |
| [ways.rivet](ways.rivet) | Where a man can stand, walk and hide, and the way from anywhere to anywhere |
| [map.rivet](map.rivet) | The map in a player's hands |
| [arms.rivet](arms.rivet) | The gun of whoever has no player, without the springs only a screen shows |
| [played.rivet](played.rivet), [cared.rivet](cared.rivet) | The tests |

The rest is the farm's, copied: the soldier and how he walks, the gun, the bullets, the view, the sounds. What both keep goes to the framework later: `wire`, `walk`, `hold`, `body`, `rounds`, `field`'s boxes, `sounds`.

## Whose work is in it

The carbine, the hands, their clips and the sounds are the farm's: see [its list](../farm/README.md#whose-work-is-in-it).
