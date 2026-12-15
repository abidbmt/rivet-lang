# Large game: Foundry (VR)

Plan step 22's VR game, written. A co-op VR arena in a dead foundry: up to eight players hold the
floor against waves of scrap automatons, with swords, a mace, a pistol and a rifle they pick up,
holster, reload by hand and swing. Played in a headset, or with a keyboard and mouse, a gamepad or
touch, the same game.

## Its features, written before any Rivet

From what the VR games in [research/large-games.md](../../research/large-games.md) do, and what
their makers struggled with ([research/large-games/vr.md](../../research/large-games/vr.md), whose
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
