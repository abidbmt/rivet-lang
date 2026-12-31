--!optimize 2
--!nolint
-- The players of a test and the remotes of its game as this server has them (`runtime::PLAY`): Instances like all others.
-- `rivet test --roblox` has tables in their place, since no script on Roblox makes a Player.
return function(S)
	local I = S.inside
	local rec, get, gap, fail, fire, make = I.rec, I.get, I.gap, I.fail, I.fire, I.make
	local methods, class_methods, server = I.methods, I.class_methods, I.server
	I.own_sources[debug.info(1, "s")] = true
	local Enum = S.Enum
	local here = {}
	local play -- what a test does with them, `runtime::PLAY`'s own

	-----------------------------------------------------------------------
	-- Players
	-----------------------------------------------------------------------

	for _, name in { "CharacterAdded", "CharacterRemoving", "Chatted", "OnServerEvent" } do
		I.driven[name] = true -- a test's player says nothing in the chat, and so nothing is told of it
	end
	local function props_of(p)
		return rec[p].props
	end
	-- As it comes in, with what a game's `StarterPlayer` says of everybody.
	function here.person(name: string, id: number, locale: string?)
		local p = make("Player", nil, true)
		local props = props_of(p)
		props.Name, props.DisplayName, props.UserId, props.LocaleId = name, name, id, locale or "en-us"
		props.AccountAge, props.Neutral, props.FollowUserId = 0, true, 0
		props.HasVerifiedBadge, props.CharacterAppearanceId = false, id
		props.GameplayPaused, props.FrustumStreaming, props.TeamColor = false, Enum.FrustumStreamingMode.Default, S.BrickColor.new("White")
		local starter = methods.GetService(S.game, "StarterPlayer")
		for _, key in S.AS_ALL do
			props[key] = get(starter, rec[starter], S.THERE[key] or key)
		end
		props.Presence, props.MembershipType = Enum.PlayerPresence.Loading, Enum.MembershipType.None
		make("Backpack", p, true)
		make("StarterGear", p, true)
		make("PlayerGui", p, true)
		return p
	end
	function here.enter(p)
		local players = server.services.Players
		I.set_parent(p, players)
		here.tell(players, "PlayerAdded", p)
	end
	-- What Roblox itself tells of runs at once, before a script goes on.
	function here.tell(i, name: string, ...)
		local s = rec[i].signals[name]
		if s ~= nil then
			s["\0now"](...)
		end
	end
	function here.body(p): any
		local body = props_of(p).Character
		return if body == I.NIL then nil else body
	end
	-- What a real body has besides, R15 or R6. Which of the two it is the game's settings say, which no test sees.
	local LIMBS = {}
	for name in string.gmatch(
		"UpperTorso LowerTorso LeftUpperArm LeftLowerArm LeftHand RightUpperArm RightLowerArm RightHand LeftUpperLeg LeftLowerLeg"
			.. " LeftFoot RightUpperLeg RightLowerLeg RightFoot Torso",
		"%a+"
	) do
		LIMBS[name] = true
	end
	for _, name in { "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Body Colors" } do
		LIMBS[name] = true
	end
	function here.set(p, key: string, v: any, own: boolean?)
		if key == "Character" and v ~= nil and not own then
			rec[v].bare = LIMBS
			rec[methods.FindFirstChildOfClass(v, "Humanoid")].bare = LIMBS
		end
		props_of(p)[key] = if v == nil then I.NIL else v
		I.changed(p, key)
	end
	-- A part of a body that no physics moves: loose, as on Roblox, and the player's own, and it stands where it was put.
	function here.stands(p, part)
		local r = rec[part]
		r.props.Anchored, r.stands, r.owner = false, true, p
	end
	-- What a player has in hand and in the bag goes with the old body, and the new one brings what everybody starts with.
	function here.packs(p)
		local old = methods.FindFirstChildOfClass(p, "Backpack")
		if old ~= nil then
			methods.Destroy(old)
		end
		local pack = make("Backpack", nil, true)
		for _, from in { methods.GetService(S.game, "StarterPack"), methods.FindFirstChildOfClass(p, "StarterGear") } do
			for _, k in methods.GetChildren(from) do
				local copy = methods.Clone(k)
				if copy ~= nil then
					I.set_parent(copy, pack)
				end
			end
		end
		I.set_parent(pack, p)
	end
	function here.is_player(v): boolean
		return type(v) == "userdata" and rec[v] ~= nil and rec[v].class.name == "Player"
	end

	-- `added` runs for a character that a script gives.
	local function follows(p, key: string, v, old)
		local props = props_of(p)
		if key == "Character" then
			local removing = rec[p].signals.CharacterRemoving
			if old ~= nil and old ~= I.NIL and removing ~= nil and #removing["\0list"] > 0 then
				gap("can't say whether `CharacterRemoving` tells of a body that a script puts another in place of")
			elseif v ~= nil and v ~= I.NIL then
				fire(p, "CharacterAdded", v)
			end
		elseif key == "Team" then
			local none = v == nil or v == I.NIL
			if props.Neutral ~= none then
				here.set(p, "Neutral", none)
			end
			if not none then
				here.set(p, "TeamColor", get(v, rec[v], "TeamColor"))
			end
		elseif key == "TeamColor" or key == "Neutral" then
			gap(`can't say which team a player is in once a script sets \`Player.{key}\``)
		end
	end
	S.hands.after.Player = function(p, r, key: string, v, old)
		if r.side == server then
			follows(p, key, v, old)
		end
	end

	class_methods.Player = {
		Kick = function(p)
			S.task.spawn(play.leave, p)
		end,
		LoadCharacterAsync = function(p)
			play.load(p)
		end,
		-- A test player sends nothing over a network, unless `--ping` gives one.
		GetNetworkPing = function()
			return if S.sides ~= nil then S.sides.ping() else 0
		end,
		-- From the head, and 0 without a character, as on Roblox.
		DistanceFromCharacter = function(p, point: vector)
			local body = here.body(p)
			local head = body and methods.FindFirstChild(body, "Head")
			return if head ~= nil then (head.Position - point).Magnitude else 0
		end,
	}

	-----------------------------------------------------------------------
	-- Remotes
	-----------------------------------------------------------------------

	-- What the server sent through each, for a test to read (`rivet_keep_sent`).
	function here.kept(r)
		local of = rec[r]
		if of.kept == nil then
			of.kept = { sent = {}, room = 64, asks = 0 }
		end
		return of.kept
	end
	function here.is_heard(r): boolean
		local s = rec[r].signals.OnServerEvent
		return s ~= nil and #s["\0list"] > 0
	end
	function here.is_remote(r): boolean
		return rec[r] ~= nil and (rec[r].class.name == "RemoteEvent" or rec[r].class.name == "UnreliableRemoteEvent")
	end
	local function sends(everybody: boolean)
		return function(r, p, ...)
			if everybody then
				play.send(r, nil, p, ...)
			elseif not here.is_player(p) then
				fail("FireClient: player argument must be a Player object")
			else
				play.send(r, p, ...)
			end
		end
	end
	for _, class in { "RemoteEvent", "UnreliableRemoteEvent" } do
		class_methods[class] = {
			FireClient = sends(false), FireAllClients = sends(true),
			FireServer = function()
				fail("FireServer can only be called from the client")
			end,
		}
	end

	-- `play`: what the test does when a player is kicked (`leave`), gets a new body (`load`) or is sent a call (`send`).
	-- `ids` are the numbers of those who came, by their names, `remotes` the game's own, and `bodiless` who was asked for a
	-- character that isn't there.
	function here.begin(its, ids: { [string]: number }, remotes: { any }, bodiless: { [any]: boolean })
		play, S.bodiless = its, bodiless
		class_methods.Players.GetNameFromUserIdAsync = function(_, id: number)
			S.task.wait()
			for name, one in ids do
				if one == id then
					return name
				end
			end
			return gap("can't say whose the number of a player is who isn't one of the test's")
		end
		S.remote_made = function(r)
			table.insert(remotes, r)
		end
	end
	return here
end
