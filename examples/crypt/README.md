# The crypt

The slice of the plan with swords (step 7): three friends, a crypt under a chapel, and a rush of forty. The fighters are skins on bones, and the crypt round them is stone. It holds the fight, from the steps to the chest, through the rush and out, and what you carry out of it.

You are not a Roblox character. A fighter is a thing of [rivet.act](../../framework/act.md): one step moves it, 60 times a second, on the server and at once on your own machine. An enemy is the same thing, whose keys the server presses.

The fight itself is every game's: [rivet.moves](../../framework/moves.rivet) is a move said once, [rivet.melee](../../framework/melee.rivet) the blows, the shield, the parry and who is struck, and [rivet.turns](../../framework/turns.rivet) how enemies come, wait their turn and strike. What is here is this crypt's: its numbers, its kinds, what they see and hear.

**Your screen is right.** A player's blow is judged by where their screen showed the enemy, and an enemy's blow by where the player's screen showed the sword. So a shield raised in time counts, however long the way to the server. What you did to somebody shows at once, and the server dates it from the moment you saw.

**Three go down.** The game plays whoever is missing, until a player comes. Whoever falls lies there until a friend raises them; when nobody stands, the crypt keeps you. Wounds close by themselves after six quiet seconds.

**The rush breathes.** Forty come in three waves, from where nobody looks. The next one waits until it is quiet for everybody: [strain.rivet](strain.rivet) keeps how hard it is for each player.

**What you find is yours once you are out.** Something falls to each player from the chest, from every brute and for the rush. It stays yours when you get out with it, and is lost when you don't. C shows what you own. Point at a thing, and it says which numbers it changes and what each is made of. The fight and the screen take the numbers from the same place.

**The enemies are fair.** They see by the light you carry and hear your steps, so with the shield up you creep past their backs. Two strike at you at a time at most, and a brute strikes alone. Whoever you don't see waits longer, and a mark at the edge of sight shows their blow half a second or more before it lands.

**You hear a blow before you see it.** A light one is told by a short, high rasp or bark; a heavy one by a long, low growl that grows, with steel dragged up. Each kind of enemy has its own voice, from where it stands. The warning ends as the blade cuts, and breaks off when its owner is struck. A blow at you is louder than anything, and louder still from behind; everything else hushes for a moment. After it come your own blows, then the fights of others, then steps, and the room last. The room falls silent before the rush.

| File | What it holds |
|---|---|
| [numbers.rivet](numbers.rivet) | Every number that tunes the fight, under its name |
| [kinds.rivet](kinds.rivet) | Who fights here: a kind of fighter, player or enemy, is one entry with its moves, its habits and its letter on the map |
| [map.rivet](map.rivet) | The crypt, 90 by 60 metres, a letter for each metre and a half: walls for bodies, blades and looks |
| [rooms.rivet](rooms.rivet), [looks.rivet](looks.rivet) | The rooms and passages found in the map's letters, and what makes each its own |
| [masonry.rivet](masonry.rivet) | Which stone lies where, worked out from the map: a changed map builds itself anew |
| [built.rivet](built.rivet) | The dark blocks behind the stone that stop a look and a sound, and the stone on each screen |
| [lamps.rivet](lamps.rivet), [chest.rivet](chest.rivet) | Torches, candles, the moon on the steps, the air; the chest and its shrine |
| [holds.rivet](holds.rivet) | What always holds, asked while it is tested and played, and each control by itself |
| [placed.rivet](placed.rivet) | The test that nothing drawn stands more than a hand into the open floor |
| [fighter.rivet](fighter.rivet) | What a fighter is, who knows what of them, and where [the fight](../../docs/guides/swords.md) finds its part of it |
| [fight.rivet](fight.rivet) | The step: the fight, then the legs, and lying until a friend helps |
| [foes.rivet](foes.rivet) | The enemies, led by [rivet.turns](../../framework/turns.rivet): who stands where |
| [senses.rivet](senses.rivet) | Whom they see and hear |
| [ways.rivet](ways.rivet) | The ways round the walls, [rivet.ways](../../framework/ways.rivet)' over the map's stone |
| [visit.rivet](visit.rivet) | One visit from the steps to the way out, and who comes in the rush |
| [strain.rivet](strain.rivet) | How hard it is for each player now |
| [items.rivet](items.rivet) | The twelve things to find, an entry each, and every number of a fighter with things worn, from [rivet.causes](../../framework/causes.rivet) |
| [pack.rivet](pack.rivet) | What a player owns, and what is saved |
| [tooltip.rivet](tooltip.rivet), [things.rivet](things.rivet) | What a thing says of itself, and the screen of what you own |
| [friends.rivet](friends.rivet) | The friends the game plays for whoever is missing |
| [arena.rivet](arena.rivet) | The fighters on the server and on each screen |
| [keys.rivet](keys.rivet), [view.rivet](view.rivet), [hud.rivet](hud.rivet), [signs.rivet](signs.rivet) | The controls, the camera, what you are told, the marks at the edge of sight |
| [behind.rivet](behind.rivet) | How far behind the player the camera is where walls are near |
| [settings.rivet](settings.rivet) | What each player sets for themselves, with O: looking, keys, sound, picture. Alone, the crypt waits meanwhile |
| [strokes.rivet](strokes.rivet) | How a body goes in each blow, in a fall and in coming up, as numbers measured from recordings of people |
| [reel.rivet](reel.rivet), [recorded.rivet](recorded.rivet) | A blow as a recorded person made it, and how it fills the time of a move. The recordings themselves are only in a built place: they may be used and not handed on |
| [carriage.rivet](carriage.rivet), [feet.rivet](feet.rivet) | How a fighter carries their body, from what they do; where their feet stand, which never slide |
| [treads.rivet](treads.rivet), [walked.rivet](walked.rivet) | The knight's steps, chosen ten times a second from a minute and a half of recorded people |
| [pose.rivet](pose.rivet), [builds.rivet](builds.rivet), [figure.rivet](figure.rivet) | Every bone worked out from that, how long each body's bones are, and all of it from frame to frame, with its tests in [figured.rivet](figured.rivet) |
| [bodies.rivet](bodies.rivet), [blows.rivet](blows.rivet) | The fighters on the screen, and what each end of a blow looks like |
| [sounds.rivet](sounds.rivet) | Every sound, how loud it is and how far it carries, and what each kind of fighter sounds of |
| [bodies_heard.rivet](bodies_heard.rivet) | The warning before a blow, steps, falls, the player's own breath, and where their ears are |
| [fight_heard.rivet](fight_heard.rivet), [room_heard.rivet](room_heard.rivet) | What each end of a blow sounds of; torches, drips, the wind, and the rush as it comes |
| [takes.rivet](takes.rivet), [sound/](sound/credits.md) | Where each sound lies in the one uploaded file, whose recordings they are, and how they are cut |
| [taught.rivet](taught.rivet) | What the crypt teaches, a key and a few words the first time each is needed, never again to whoever has done it |
| [why.rivet](why.rivet) | What felled you: the last blows, and what each cause did to them |
| [person.rivet](person.rivet) | Somebody at the keys who sees the screen a fifth to a quarter of a second late, for tests and films |
| [guide.rivet](guide.rivet) | Shows that script the way through a whole visit |
| [viewed.rivet](viewed.rivet) | The tests that the camera is never in stone, never loses the player and never jumps, counted in seconds at the crypt's walls and on runs through its doors |
| [here.rivet](here.rivet) | In Studio, U keeps the last 15 seconds and the next 2: `python3 tools/here.py <Studio's log>` films them here and says what the rules knew |
| [played.rivet](played.rivet), [sound_played.rivet](sound_played.rivet) | The tests, and those of what a player hears |

**One finds the way by looking.** The moon shines down the steps at the end of the long passage, and the shrine with the chest glows gold at the end of the other. The hall has red cloth, one room is full of bones, one lies under water.

W, A, S and D walk, Shift runs, the mouse turns you. The left button cuts, up to three times in a row; R is the heavy blow, which beats a shield aside. The right button raises the shield: raised just before the sword arrives, it parries, and the enemy stands open. E opens the chest, and raises a friend while you hold it. C opens what you own.

## What has to hold

| What | Asked by |
|---|---|
| Everybody is on the floor and in the open, and nobody stands in a wall, in the chest or in another. Two players go through each other, so neither can shut the other in, and go apart once both stand still | [holds.rivet](holds.rivet), all the time |
| Who stands has health, and nobody has more than they can | holds.rivet, all the time |
| At most two strike at a player at a time, and a brute strikes alone | holds.rivet, all the time |
| Whoever comes in the rush reaches the players, and is held up nowhere | holds.rivet, all the time |
| Of what one wears there is one thing on each spot | holds.rivet, all the time |
| The camera is over the floor, under the roof and in no wall | holds.rivet, all the time, and [viewed.rivet](viewed.rivet) |
| Every sound has a loudness | holds.rivet, all the time |
| Each control does something, and more of it does more | holds.rivet |
| What one sees stops one, where one sees it: walls, pillars, the chest | [placed.rivet](placed.rivet), [chest.rivet](chest.rivet), and [tools/drawn.py](../../tools/drawn.py) on every triangle |
| The sword that is drawn is the one that cuts, and a foot that is down doesn't slide | [figured.rivet](figured.rivet) |
| A shield raised in time on the player's screen counts | [played.rivet](played.rivet) |
| Nobody is stuck, whatever is pressed | played.rivet |
| Whoever comes in has a place of their own, away from the enemies | played.rivet |
| Wherever the server stops, no thing is lost and none is there twice | played.rivet |
| One player who stands still keeps the others in the crypt for 90 seconds at most | played.rivet |
| A blow is heard to come | [sound_played.rivet](sound_played.rivet) |

## Whose work is in it

| What | Maker | License | Taken |
|---|---|---|---|
| The sounds, cut and layered from 96 recordings, each in [sound/credits.md](sound/credits.md) | 43 makers, in the Sonniss GameAudioGDC bundles | Sonniss GameAudioGDC, free in games | 24 December 2026 |

The crypt's stones, vaults, graves and bones are Rivet's own, shaped by [art/place/src](art/place/src/export.py). Its pictures, the chest and the figure come from Poly Haven, each with its line in [credits.toml](credits.toml). Made again from the files Poly Haven gives, in a folder for each:

```sh
python3 art/place/src/export.py art/place/kit.glb
python3 art/place/src/scans.py <files> art/place/things.glb
python3 art/place/src/pictures.py <files> art/place/grain
rivet assets . 126266032320624    # sends what changed to the scratch place
python3 art/place/materials.py    # the materials, with the pictures' ids
```
