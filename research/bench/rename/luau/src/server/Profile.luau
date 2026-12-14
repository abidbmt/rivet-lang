--!strict
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("profiles")

export type Profile = {
	coins: number,
	level: number,
}

local Profile = {}

function Profile.load(userId: number): Profile
	local saved = store:GetAsync(tostring(userId))
	return saved or { coins = 0, level = 1 }
end

function Profile.save(userId: number, profile: Profile)
	store:SetAsync(tostring(userId), profile)
end

function Profile.reward(profile: Profile, amount: number)
	profile.coins += amount
end

return Profile
