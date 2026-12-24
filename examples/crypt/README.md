# The crypt

The slice of the plan with swords (step 7): three friends, a crypt under a chapel, and a rush of forty. Everything is in grey boxes until the fight feels right. It holds the fight, from the steps to the chest, through the rush and out, and what you carry out of it.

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
| [built.rivet](built.rivet) | The grey parts made from it |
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
| [bodies.rivet](bodies.rivet), [blows.rivet](blows.rivet) | The fighters as boxes, and what each end of a blow looks like |
| [sounds.rivet](sounds.rivet) | Every sound, how loud it is and how far it carries, and what each kind of fighter sounds of |
| [bodies_heard.rivet](bodies_heard.rivet) | The warning before a blow, steps, falls, the player's own breath, and where their ears are |
| [fight_heard.rivet](fight_heard.rivet), [room_heard.rivet](room_heard.rivet) | What each end of a blow sounds of; torches, drips, the wind, and the rush as it comes |
| [takes.rivet](takes.rivet), [sound/](sound/credits.md) | Where each sound lies in the one uploaded file, whose recordings they are, and how they are cut |
| [taught.rivet](taught.rivet) | What the crypt teaches, a key and a few words the first time each is needed, never again to whoever has done it |
| [why.rivet](why.rivet) | What felled you: the last blows, and what each cause did to them |
| [person.rivet](person.rivet) | Somebody at the keys who sees the screen a fifth to a quarter of a second late, for tests and films |
| [guide.rivet](guide.rivet) | Shows that script the way through a whole visit |
| [played.rivet](played.rivet), [sound_played.rivet](sound_played.rivet) | The tests, and those of what a player hears |

W, A, S and D walk, Shift runs, the mouse turns you. The left button cuts, up to three times in a row; R is the heavy blow, which beats a shield aside. The right button raises the shield: raised just before the sword arrives, it parries, and the enemy stands open. E opens the chest, and raises a friend while you hold it. C opens what you own.

## Whose work is in it

| What | Maker | License | Taken |
|---|---|---|---|
| The sounds, cut and layered from 95 recordings, each in [sound/credits.md](sound/credits.md) | 42 makers, in the Sonniss GameAudioGDC bundles | Sonniss GameAudioGDC, free in games | 24 December 2026 |
