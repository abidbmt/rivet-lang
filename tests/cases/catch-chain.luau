-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function kept(name: string, key: string)
	local _1
	local _3, _2 = pcall(DataStoreService.GetDataStore, DataStoreService, name)
	if not _3 then _2 = {rivet_err, tostring(_2)} end

	if type(_2) ~= "table" then
		local object = _2
		local _5 = object or error("`DataStoreService.GetDataStore(name)` is nil")
		local _6, _7, _8 = pcall(_5.GetAsync, _5, key)
		local _4 = if _6 then {_7, _8} else {rivet_err, tostring(_7)}
		_1 = _4
	else
		local why = _2[2]
		_1 = {rivet_err, why}
	end

	if not (type(_1) == "table" and _1[1] == rivet_err) then
		return "loaded"
	else
		return "stopped"
	end
end

local function sent(value)
	local store = DataStoreService:GetDataStore("RivetCatch")

	if store == nil then
		return {rivet_err, "no store"}
	end

	local _10 = store
	local _12, _11 = pcall(HttpService.JSONEncode, HttpService, value)
	if not _12 then return {rivet_err, tostring(_11)} end
	local _13, _9 = pcall(_10.SetAsync, _10, "k2", _11)
	if not _13 then return {rivet_err, tostring(_9)} end
	return "kept"
end

local function named(store: string)
	local _16, _15 = pcall(DataStoreService.GetDataStore, DataStoreService, store)
	if not _16 then return {rivet_err, tostring(_15)} end
	local _14 = _15

	if _14 == nil then
		_14 = error("`DataStoreService.GetDataStore(store)` is nil")
	end

	local _17 = _14
	local _18, _19, _20 = pcall(_17.GetAsync, _17, "k1")
	if not _18 then return {rivet_err, tostring(_19)} end
	local _ = {_19, _20}
	return "named"
end
