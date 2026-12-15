-- Roblox's User (creator-docs datatypes/User.yaml, 2026-12-12): "a user's domain-scoped
-- identity", `Player.User`, `User.fromId(domainUserId)`, which takes a domain user id "above the
-- global user ID range", and `UserService:GetUserFromGlobalUserIdAsync(userId)` for an account's
-- global id. Roblox's own API takes it for a user id since release 0.751. On Roblox only.
return function(Packages)
	if __standin then
		return nil
	end
	local UserService = game:GetService("UserService")
	return {
		id = {
			user = function(n: number)
				return User.fromId(n)
			end,
			same = function(a, b): boolean
				return a == b
			end,
		},
		extra = {
			{ "User.fromId(1) is GetUserFromGlobalUserIdAsync(1), global user 1", function()
				return User.fromId(1) == UserService:GetUserFromGlobalUserIdAsync(1)
			end },
			{ "Players:GetNameFromUserIdAsync(User.fromId(1))", function()
				return game:GetService("Players"):GetNameFromUserIdAsync(User.fromId(1))
			end },
			{ "Players:GetNameFromUserIdAsync(UserService:GetUserFromGlobalUserIdAsync(1))", function()
				return game:GetService("Players"):GetNameFromUserIdAsync(UserService:GetUserFromGlobalUserIdAsync(1))
			end },
			{ "a map keyed by GetUserFromGlobalUserIdAsync(1), read with it asked again", function()
				local seen = {}
				seen[UserService:GetUserFromGlobalUserIdAsync(1)] = true
				return seen[UserService:GetUserFromGlobalUserIdAsync(1)] == true
			end },
			{ "Players:GetPlayerByUserId(game.PlaceId), a place id for a user id", function()
				return typeof(game:GetService("Players"):GetPlayerByUserId(game.PlaceId))
			end },
			{ "BadgeService:UserHasBadgeAsync(1, game.PlaceId), a place id for a badge id", function()
				return typeof(game:GetService("BadgeService"):UserHasBadgeAsync(1, game.PlaceId))
			end },
			{ "User.fromId(1.5), its Id", function()
				return User.fromId(1.5).Id
			end },
			{ "User.fromId(-1), made", function()
				return typeof(User.fromId(-1))
			end },
			{ "User.fromId(\"1\"), made", function()
				return typeof(User.fromId("1" :: any))
			end },
		},
	}
end
