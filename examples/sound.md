# What a game sounds like

Every sound goes through `rivet.sound`: [the guide](../docs/guides/sounds.md) has a shot, an engine, a room, words and tests, and `rivet doc rivet.sound` its names. `rivet.motor` is one engine voice for every game. Music that follows the game is `rivet.music`, and [its guide](../docs/guides/music.md) says how the files are cut. How a file becomes a sound is [docs/guides/assets.md](../docs/guides/assets.md). What was measured is in `/mnt/project-files/rivet/overhaul/trials/`: `sound/`, `crypt/sound/`, `road/sound/`, `flight/sound/`, each with its `tools/`.

## What a sound is for

- **It tells the player what to decide.** Write the table first: what they need to know, and what tells them. A light blow and a heavy one, loaded, who comes and from where.
- **It gives way.** Say what comes before what: a warning, then what hits you, your own, others', steps, the room. `hushes` makes all else give way to one sound.
- **It is never dead silent and never the same twice in a row.** Wind, birds and creaks lie under it. Quiet is part of it.
- **It fits what is seen.** A wall dulls a sound where one sees the wall, and what loses power sounds like it.
- **No player types what is spoken.** Radio, names and orders never read players' text aloud.

## Making it

- **Cut many sounds into one file** and play stretches of it: Roblox counts uploads of sound. `trials/flight/sound/tools/cut.py` does it.
- **Uploads** go to `scratch` in `tools/roblox-test-place.json`, never to the owner's test place.
- **Free recordings only,** each with its line in `credits.toml`: maker, source, license, date.
- **Nothing clips.** Keep the limiter out of the mix: a blow that pushes into it gets quieter, not louder. It begins at -1 dB. Add up what starts together, a shot and its echo in the open, in a yard and in a room, each take times its `loud`: the sum's peak stays at -2.5 dB or below in the open. On the farm two sounds that each stayed below it came to +1.2 dB in a room.

## What a real shot does

Measured on 25 December 2026: 37 recordings of rifles and machine guns, and the levels of an army rifle, an SA80, from 50 to 300 metres in front ([Paddan and Lower, 2016](https://eprints.soton.ac.uk/390601)). `/mnt/project-files/rivet/overhaul/trials/shots/` has the table and the tools.

| | Real | The farm until then | The farm now |
|---|---|---|---|
| Echo beside the gun, 0.4 to 0.8 s after, against the shot | -44 dB, -30 a few metres farther | -15 | -33 |
| Middle of the shot's tones at 50 m, at 300 m | 120 to 1,000 Hz, 220 to 540 | 150, 105 | 670, 570 |
| Bullet that passes 5 m off, against its gun at 200 m | 24 dB louder | 4 dB quieter | 3 dB louder |
| The gun from 50 to 300 m | 31 dB quieter | 11 | 13 |

- **Near is dry, far is echo.** One loud echo at every distance sounds like a hall.
- **Far isn't dull.** 300 metres of air take 1 dB at 1,000 Hz and 8 at 4,000. A far gun loses its sharpness, not its middle.
- **The last two rows stay short of the real thing on purpose:** a gun 31 dB quieter is gone in the wind, and the player has to hear where the fight is.

## Judging it

- **Louder sounds better in every comparison.** Make both equally loud first.
- **A peak at or over 0 dB in a film is the film's, not the game's.** `rivet.sound` ends in a limiter at -1 dB. The farm's shots, held to -1 dB and saved as a film saves its sound (AAC), came back 6 to 7 dB higher at 96 kbit a second and 4 at 192, a few samples long. Whether the limiter is pushed is worked out from the sound files, not read from a film.
- **Nobody here can hear.** Two measuring listeners that agree are worth more than one, and the owner's ear more than both. Say that a program measured it.
- **`tools/watch.py` plays a game's sounds as loud as the game does,** but not its walls and rooms: those need the owner's PC, one film for each new build.
- **Beside many real recordings,** as with what one sees ([looks.md](looks.md), "Real examples"): what they share is how it sounds, what one alone has is that place or that microphone.
- **For the owner:** the same half minute before and after, in one film, with what to listen for in one line each.
