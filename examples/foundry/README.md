# Large game: Foundry (VR)

Plan step 22's VR game, written. A co-op VR arena in a dead foundry: up to eight players hold the
floor against waves of scrap automatons, with swords, a mace, a pistol and a rifle they pick up,
holster, reload by hand and swing. Played in a headset, or with a keyboard and mouse, a gamepad or
touch, the same game.

## Its features, written before any Rivet

From what the VR games in [research/large-games.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/large-games.md) do, and what
their makers struggled with ([research/large-games/vr.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/large-games/vr.md), whose
numbers are in brackets). The game isn't picked to fit Rivet's forms.

**The body**

1. The head and both hands are tracked, and the camera is the head. Every VR game.
2. Hands that collide: a hand stops at a wall, a table or an enemy, and a ghost shows where the real
   hand is. Boneworks, Blade and Sorcery, Hellsplit. Each hand is its own assembly, owned by its
   player, moved by capped forces toward the tracked hand [1, 2, 7].
3. Recenter from the wrist. Nexus VR, Into the Radius [6].
4. Roblox's own camera and walking, with the player's comfort settings: vignette, stepped or smooth
   turning [15].

**Grabbing**

5. Grip near something to take it: by its handle, held as the item says, or anywhere on a loose
   part, held where the hand closed. Pavlov, Onward, Blade and Sorcery, VTOL VR's soft grab [21].
6. Open the hand to drop it; let go while moving to throw it at the hand's speed [4].
7. Two hands: the other hand on a rifle's foregrip or a sword's pommel aims it from both. Pavlov,
   Onward, Blade and Sorcery, Boneworks [5].
8. Weight: a heavy item lags behind the hand. Boneworks, Blade and Sorcery [7].

**Slots on the body**

9. Two hip holsters and a back slot: bring an item there and let go to stow it; grip there to draw
   it. Onward, Pavlov, Into the Radius, Boneworks.
10. A chest pouch gives a fresh magazine for the gun in the other hand. Pavlov, Onward.

**Guns**

11. A pistol and a rifle. The trigger fires the round in the chamber; a button drops the magazine; a
    new one goes in by hand at the well; the slide or charging handle is pulled back to chamber a
    round. Pavlov, Onward, Into the Radius, Contractors, Boneworks.
12. Recoil kicks the gun in the hand; a flash and a shot's sound.
13. The server judges a shot from where the hand was when the trigger went, checked [12, 13].

**Melee**

14. A sword, an axe and a mace: damage from the speed of the edge where it meets, more for a stab
    or a heavy swing, none for a slow touch. Blade and Sorcery, Hellsplit, Boneworks [20].
15. Blocking: an enemy's strike stops on a weapon held in its path. Blade and Sorcery, Hellsplit.

**Enemies**

16. Automatons walk to the nearest player, wind up and strike; a hard hit staggers one, a parry
    knocks it back, and it falls apart when it breaks. Blade and Sorcery, Hellsplit, Arizona
    Sunshine.
17. Three kinds: a brawler, a shield bearer whose shield stops blows from the front, a gunner who
    shoots from range. Waves grow in number and kind.

**Players**

18. Health; a hit to the head hurts more; a player who goes down drops what they held and comes back
    with the next wave. Onward and Pavlov's co-op.
19. The controller buzzes in the hand that fires, hits or is hit. Every VR game.
20. A watch on the wrist: health, the ammo of the gun in hand, the wave and coins; no flat screen in
    a headset. Onward, Into the Radius, Pavlov.

**Co-op**

21. Up to eight players in a server, each seeing the others' hands and what they hold. Pavlov,
    Onward, Contractors.
22. Between waves, a rack where weapons are bought with the coins kills give. Pavlov, Hellsplit.
23. Kept between visits: coins, weapons owned, the best wave reached.

**Without a headset**

24. A player with no headset plays the same game: the right hand is where the mouse, the gamepad's
    middle of the screen or a tap aims, buttons grab, drop and fire, and moving the mouse swings the
    held weapon. Roblox's VR guidelines: avoid platform-dependent code [11].

**Not in it, and why**

- A whole physics body, legs and climbing (Boneworks): three years of work for its makers [7];
  Roblox gives the character, and the hands are what the fighting needs.
- Fighting other players (Blade and Sorcery's first design): physics over a network made it
  unsatisfying [19], and the same holds on Roblox.
- Slow motion (Superhot, Blade and Sorcery): one player's time can't slow on a shared server.
- Finger tracking: Roblox gives a hand's pose and its buttons, no fingers.

## How it plays

In a headset: squeeze a grip near something to take it, open the hand to drop it, or let go while
swinging to throw it. Let go at a hip or over the shoulder to holster; grip there to draw. With a
gun in one hand, the other grips the chest for a fresh magazine, brings it to the well, and pulls
the slide back. The trigger fires; B or Y drops the magazine. The other hand on a rifle's foregrip
or a sword's pommel holds it with both. Touch the brass button on the watch to recenter.

Without a headset: E takes what you look at and puts it away again, Q does the same for the left
hand, a click fires, R reloads, and moving the mouse fast swings what you hold. A gamepad and a
phone have the same, on their own buttons.

The rack on the north wall sells the axe (60 coins), the mace (120) and the rifle (200) between
waves; the sword and pistol are free. Each automaton broken pays its breaker. Coins, weapons owned
and the best wave are kept.

## How the features were built

Each feature above is in the game, with one change from the list: feature 2's hands stop at a wall
by a ray from the head, not by forces on a physics body. A hand drawn by physics can't be tested off
Roblox, and a ray stops it the same; the ghost still shows where the real hand is. Thrown and
dropped things fly by the game's own steps for the same reason, and land where a ray meets the
floor, so every test plays them.

Pains it removes ([pains.md](../../pains.md)): 4 (the automaton's mind and the wave's stage are state machines),
11 and 16 (every pose a client sends is checked and pulled back to its reach, with no code in the
game), 14 and 15 (the held-item math in rules.rivet runs on the server and on each client, and a pose
read on the wrong side is a compile error), 18 (a player's hands go with them, `until stay`).

It brought `@track` and `@reach` for heads and hands, and `vr:` for a headset's buttons
([decision](../../decisions/2026-12-15-1520-heads-and-hands-are-input.md)).

`rivet check` reads it in 0.05 s and `rivet build` writes it in 0.2 s (release build, the cloud
container, 15 December). A client sends its hands at most 20 times a second, and only while one
moves.

About 2,840 lines of Rivet, in twelve files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | What can be held and how, the automatons, slots, blows, blocks, waves, and their 12 tests |
| [look.rivet](look.rivet) | Colours, and what each weapon and automaton looks like |
| [sounds.rivet](sounds.rivet) | The shots, the magazine, the swish, the hit, the clang and the wreck |
| [body.rivet](body.rivet) | The input struct `Body`: head, hands and buttons; `Fighter` and the saved `Smith`; each hand's speed, the hands every other player sees, and the buzz in a controller |
| [items.rivet](items.rivet) | The tag struct `Item`; taking, holding, holstering, throwing and flying; the pouch and the rack |
| [guns.rivet](guns.rivet) | Firing, the magazine out and in, the slide, reloading without a headset |
| [melee.rivet](melee.rivet) | A blade swept through what lies in its path, and the damage by its speed |
| [foes.rivet](foes.rivet) | The automatons, their minds, blows and bolts; blocking and knocking back; a player going down |
| [waves.rivet](waves.rivet) | The break, the wave and the loss, the `synced var stage` |
| [hall.rivet](hall.rivet) | The foundry: walls, furnaces, the rack, the doors, the balcony |
| [hands.rivet](hands.rivet) | Each client's own hands, ghosts and held things at the frame rate, the recoil, and the watch |
| [main.rivet](main.rivet) | The start |
