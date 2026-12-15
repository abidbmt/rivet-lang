--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-data-stores.rivet at -O1. Edit the Rivet file, not this one.
local DataStoreService = game:GetService("DataStoreService")
local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local store = DataStoreService:GetDataStore("RivetCoins") or error("`DataStoreService.GetDataStore(\"RivetCoins\")` is nil")
local board = DataStoreService:GetOrderedDataStore("RivetBoard") or error("`DataStoreService.GetOrderedDataStore(\"RivetBoard\")` is nil")
local key: string = `player-{math.random(1, 1000000)}-{os.time()}`

local function shown(info)
	local _1 = info

	if _1 == nil then
		return "no info"
	end

	local info = _1
	local ids: {any} = info:GetUserIds()
	local tag: string = info:GetMetadata()["tag"]

	if tag == nil then
		tag = "none"
	end

	return `ids {#ids} tag {tag} version {string.len(info.Version) > 0}`
end

local missing, missing_info = store:GetAsync(key)
rivet_logs:Output("missing: {missing == nil} {shown(missing_info)}", { ["missing == nil"] = tostring(missing == nil), ["shown(missing_info)"] = shown(missing_info) })
local first_info: string = "unseen"

local function _2(old, info)
	first_info = shown(info)
	local had: number = old

	if had == nil then
		had = 0
	end

	return had + 10, {1234}, {["tag"] = "fire"}
end

local coins, info = store:UpdateAsync(key, _2)
local now: number = coins
rivet_logs:Output("updated: {now} {shown(info)}, the transform saw {first_info}", { now = now, ["shown(info)"] = shown(info), first_info = first_info })

local function _3(old, info)
	local had: number = old
	return had + 5, (if info ~= nil then info:GetUserIds() else nil) or {}, (if info ~= nil then info:GetMetadata() else nil) or {}
end

local kept, kept_info = store:UpdateAsync(key, _3)
local kept_coins: number = kept
rivet_logs:Output("kept: {kept_coins} {shown(kept_info)}", { kept_coins = kept_coins, ["shown(kept_info)"] = shown(kept_info) })

local function _4(old, info)
	local had: number = old
	return had + 1, {}, {}
end

local cleared, cleared_info = store:UpdateAsync(key, _4)
local cleared_coins: number = cleared
rivet_logs:Output("cleared: {cleared_coins} {shown(cleared_info)}", { cleared_coins = cleared_coins, ["shown(cleared_info)"] = shown(cleared_info) })

local function _5(old, info)
	return nil
end

local same, same_info = store:UpdateAsync(key, _5)
rivet_logs:Output("cancelled: {same == nil} {shown(same_info)}", { ["same == nil"] = tostring(same == nil), ["shown(same_info)"] = shown(same_info) })
local total: number, total_info = store:IncrementAsync(key, 4, {99})
rivet_logs:Output("incremented: {total} {shown(total_info)}", { total = total, ["shown(total_info)"] = shown(total_info) })
local version: string? = store:SetAsync(key, 100)
local old, old_info = store:GetVersionAsync(key, version or error("`version` is nil"))
local old_coins: number = old
rivet_logs:Output("version: {old_coins} {shown(old_info)}", { old_coins = old_coins, ["shown(old_info)"] = shown(old_info) })
local removed, removed_info = store:RemoveAsync(key)
local removed_coins: number = removed
rivet_logs:Output("removed: {removed_coins} {shown(removed_info)}", { removed_coins = removed_coins, ["shown(removed_info)"] = shown(removed_info) })
local gone, gone_info = store:RemoveAsync(key)
rivet_logs:Output("removed again: {gone == nil} {shown(gone_info)}", { ["gone == nil"] = tostring(gone == nil), ["shown(gone_info)"] = shown(gone_info) })

local function _6(old, info)
	local had: number = old

	if had == nil then
		had = 0
	end

	return had + 3, {}, {}
end

local score, score_info = board:UpdateAsync(key, _6)
local points: number = score
rivet_logs:Output("board: {points} {shown(score_info)}", { points = points, ["shown(score_info)"] = shown(score_info) })
local next: number, _ = board:IncrementAsync(key, 2)
rivet_logs:Output("board incremented: {next}", { next = next })
local unversioned: string? = board:SetAsync(key, 1)
rivet_logs:Output("board version: {unversioned == nil}", { ["unversioned == nil"] = tostring(unversioned == nil) })
local _ = {board:RemoveAsync(key)}
return nil
