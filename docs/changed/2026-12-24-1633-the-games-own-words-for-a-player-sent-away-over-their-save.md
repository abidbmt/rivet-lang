# The game's own words for a player sent away over their save

A player whose save couldn't be kept on a server was let go with Rivet's words, in English, whatever language they read. Now they read Rivet's words in 18 languages, and a game says it in its own with a `text` block of three lines. [What a player reads](../guides/saving.md#what-a-player-reads-when-they-are-sent-away)

```luau,before
local AWAY = {
	en = "Your garden is still open on another server. Come back in a few minutes!",
	es = "Tu jardín sigue abierto en otro servidor. ¡Vuelve en unos minutos!",
}

player:Kick(AWAY[string.sub(player.LocaleId, 1, 2)] or AWAY.en)
```

```rivet,new
saved struct Garden {
    coins: int = 0
}

text SentAway in English {
    Elsewhere => "Your garden is still open on another server. Come back in a few minutes!"
    OldServer => "We've just updated, and this server hasn't. Join again!"
    Unreachable => "Your garden is safe, but Roblox can't open it now. Come back in a few minutes!"
}

text SentAway in Spanish {
    Elsewhere => "Tu jardín sigue abierto en otro servidor. ¡Vuelve en unos minutos!"
    OldServer => "Acabamos de actualizar, y este servidor no. ¡Vuelve a entrar!"
    Unreachable => "Tu jardín está a salvo, pero Roblox no puede abrirlo ahora. ¡Vuelve en unos minutos!"
}
```
