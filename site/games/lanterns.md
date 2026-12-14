# Game 9: Lanterns

A meadow by a lake at night. Write a wish and release it as a paper lantern; others click it to light it brighter. Every wish passes Roblox's text filter, and every call that can fail says so.

## beside: A call to Roblox that can fail
rivet: lanterns.rivet "fn shown_wish"

`try` before a call that can fail turns its error into an `Err` the function gives back; the caller must `match` it to get the wish. By hand, each call is wrapped in `pcall`, and nothing makes the caller look at what came back.

```luau
local function shownWish(player: Player, wish: string): (boolean, string)
	local ok, filtered = pcall(function()
		return TextService:FilterStringAsync(wish, player.UserId)
	end)

	if not ok then
		return false, tostring(filtered)
	end

	if filtered == nil then
		return false, "no filter result"
	end

	local shownOk, shown = pcall(function()
		return filtered:GetNonChatStringForBroadcastAsync()
	end)

	if not shownOk then
		return false, tostring(shown)
	end

	return true, shown
end
```

## beside: The wish's own rules, as a Result
rivet: rules.rivet "pub fn check_wish"

What can go wrong is an enum, `WishError`, so `why(e)` must say something for every case. By hand, errors are strings, and a new one is easy to leave out of the message.

```luau
local function checkWish(text: string, sparks: number, sinceLast: number): (string?, string?)
	local wish = string.match(text, "^%s*(.-)%s*$")

	if wish == "" then
		return nil, "Empty"
	end

	if string.len(wish) > WISH_LIMIT then
		return nil, "TooLong"
	end

	if sparks < LANTERN_COST then
		return nil, "TooPoor"
	end

	if sinceLast < WAIT then
		return nil, "TooSoon"
	end

	return wish, nil
end
```

## slip: A failure left unhandled
lanterns.rivet: `        Err(problem) => print("No region for {player.Name}: {problem}")` → ``

In Luau, `pcall`'s `false` is easy to skip: the next line reads the error message as if it were the region.

## slip: A character that may not be there
lanterns.rivet: `let head = player.Character?.Head` → `let head = player.Character.Head`

In Luau, a player who is respawning has no character, and the lantern never launches.

## slip: An error with no message
rules.rivet: `        TooSoon => "Your last lantern is still lifting off"` → ``

In Luau, the player is told `nil`, or nothing.
