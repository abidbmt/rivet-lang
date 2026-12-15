-- Pain 53: every library in the collection that makes a web request for a game, beside the same
-- by hand and in Rivet. Each version is a file in web/ (web/ts/src/ for the roblox-ts ones),
-- written as its README or its own code writes it, and hands this file
--   get(url, key)   one GET of url with the key, a Secret, in a header: the answer's coins
--   check(body)     the coins read from an answer's body, checked as the version checks them
-- The service and HttpService's requests are web/standin.luau's: each path answers the same for
-- every version (a 404, a 429 and then a 200, ...), and no request leaves the machine. Off Roblox
-- the clock is virtual, so a wait of 30 s takes none. Then the costs, on and off Roblox: reading
-- one answer, 10,000 at a time, the middle of 5 rounds, and one whole request where a version
-- answers without waiting a frame. Built and run by research/bench/web.sh.
local ONLY = if __only then string.split(__only, ";") else nil -- names split by ";", since one has a comma
-- Every line is kept and printed at the end: on Roblox a task keeps only the last of what it
-- prints, and a library that warns on each request (Trello) would push the rest out.
local said = {}
local function say(line: string)
	table.insert(said, line)
end
local clock = os.clock
local CALLS, ROUNDS = 10000, 5
local BASE = "https://svc.test/"
local OK_BODY = '{"name":"Ana","coins":12}'

local names = {
	"by hand",
	"by hand, Roblox's advice",
	"Rivet",
	"HttpPromise",
	"Fetch",
	"http",
	"requestly",
	"http-queue",
	"@rbxts/fetch",
	"@rbxts/fetch-patched",
	"tool_pack",
	"Alloy's Net",
	"PlayFab",
	"Supabase",
	"Trello",
}
local files = {
	["by hand"] = "by-hand",
	["by hand, Roblox's advice"] = "by-hand-advice",
	["Rivet"] = "rivet",
	["HttpPromise"] = "httppromise",
	["Fetch"] = "fetch",
	["http"] = "ratplier-http",
	["requestly"] = "requestly",
	["http-queue"] = "http-queue",
	["@rbxts/fetch"] = "fetch",
	["@rbxts/fetch-patched"] = "fetch-patched",
	["tool_pack"] = "tool-pack",
	["Alloy's Net"] = "alloy-net",
	["PlayFab"] = "playfab",
	["Supabase"] = "supabase",
	["Trello"] = "trello",
}
-- The roblox-ts versions are compiled into Game/ts, beside the Luau ones in Game.
local compiled = { ["@rbxts/fetch"] = true, ["@rbxts/fetch-patched"] = true, ["tool_pack"] = true, ["Supabase"] = true }

local web = require(Packages.Game.standin)(Packages, if __standin then nil else game:GetService("HttpService"))
-- Each version's and library's `game:GetService` comes here (web.sh builds with --game): the
-- stand-in for HttpService, Packages for ReplicatedStorage, where roblox-ts looks for its
-- runtime, and Roblox's own for the rest.
__bench_game = {
	GetService = function(_, name)
		if name == "HttpService" then
			return web.HttpService
		elseif name == "ReplicatedStorage" then
			return Packages
		end
		return game:GetService(name)
	end,
}

local scenarios = {
	{ "ok", "a 200 with the coins" },
	{ "missing", "a 404" },
	{ "busy", "a 429 saying retry-after: 2, in HTTP/2's lower case, then a 200" },
	{ "busy-capital", "a 429 saying Retry-After: 2, in HTTP/1.1's capitals, then a 200" },
	{ "broken", "a 503, then a 200" },
	{ "not-json", "a 200 of HTML" },
	{ "wrong-type", 'a 200 whose coins are the text "12"' },
	{ "created", "a 201 with an empty body" },
	{ "budget", "Roblox's 500 a minute spent (the request stops), then a 200" },
	{ "cloud-budget", "Roblox's Open Cloud budget spent (the request stops), then a 200" },
	{ "timeout", "a timeout (the request stops), then a 200" },
}

local function cut(text: string, n: number)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "^[%w%._%-%[%]\"@/ ]+:%d+: ", "")
	text = string.gsub(text, "table: 0x%x+", "table: 0x...")
	return if #text > n then string.sub(text, 1, n) .. "..." else text
end
local function show(value: any): string
	if type(value) == "number" then
		return string.format("%.10g", value)
	elseif type(value) == "string" then
		return `"{cut(value, 60)}"`
	elseif value == nil then
		return "nil"
	end
	return `({typeof(value)}) {cut(tostring(value), 60)}`
end
local function middle(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end
local function plural(n: number, word: string)
	return `{n} {word}{if n == 1 then "" else "s"}`
end

local KEY_HEADERS = { "x-api-key", "X-SecretKey", "apikey", "Authorization" }
local function keyShown(headers): string
	for _, name in KEY_HEADERS do
		local v = headers[name]
		if v ~= nil then
			return if web.isSecret(v) then `{name}: the Secret` else `{name}: the text "{cut(tostring(v), 40)}"`
		end
	end
	return "no key"
end

-- One request of a version, off Roblox: what reached the caller, how many requests went out, and
-- how long it took on the virtual clock, up to five minutes.
local function attempt(v, path: string, key)
	web.reset()
	local start = time()
	local done, ok, got, at = false, nil, nil, nil
	task.spawn(function()
		ok, got = pcall(v.get, BASE .. path, key)
		done, at = true, time()
	end)
	__flush(300)
	__drop()
	local sent = #web.sent
	if not done then
		return `still waiting after 300 s, {plural(sent, "request")}`, sent
	end
	local took = math.floor((at - start) * 10 + 0.5) / 10
	local after = `{plural(sent, "request")}, {took} s`
	if ok then
		return `gives {show(got)}, {after}`, sent
	end
	return `stops: {cut(tostring(got), 110)}, {after}`, sent
end

local function cost(f: (number) -> any): number
	local samples = {}
	for round = 1, ROUNDS do
		local t0 = clock()
		for i = 1, CALLS do
			f(i)
		end
		samples[round] = (clock() - t0) / CALLS * 1e6
	end
	return middle(samples)
end
-- Runs f once in a thread of its own: "done" if it ended without waiting, "waits" if it waits,
-- or why it stopped.
local function atOnce(f): string
	local thread = coroutine.create(f)
	local ok, err = coroutine.resume(thread)
	if not ok then
		return `stops: {cut(tostring(err), 120)}`
	end
	return if coroutine.status(thread) == "dead" then "done" else "waits"
end

local function run(name: string)
	local folder = if compiled[name] then Packages.Game.ts else Packages.Game
	local v = require(folder[files[name]])(Packages, web)
	local key = web.secret("bank_key", "k-0123456789")

	if __standin then
		for _, s in scenarios do
			say(`probe | {name} | {s[2]} | {(attempt(v, s[1], key))}`)
		end
		-- What went out for the 200: the address as sent, and the key.
		attempt(v, "ok", key)
		local first = web.sent[1]
		if first then
			say(`probe | {name} | sent | {first.method} {first.url} | {keyShown(first.headers)}`)
		else
			say(`probe | {name} | sent | nothing`)
		end
	end

	-- The costs.
	if v.check then
		if pcall(v.check, OK_BODY) then
			say(string.format("time | %s | one answer read and checked | %.3f us", name, cost(function()
				return v.check(OK_BODY)
			end)))
		else
			say(`time | {name} | one answer read and checked | stops`)
		end
	end
	local whole = function()
		web.reset()
		return v.get(BASE .. "ok", key)
	end
	local once = atOnce(whole)
	if once == "done" then
		say(string.format("time | %s | one request to an answer that comes at once | %.3f us", name, cost(function()
			web.reset()
			v.get(BASE .. "ok", key)
		end)))
	elseif once == "waits" then
		say(`time | {name} | one request to an answer that comes at once | waits for the next frame or later`)
	else
		say(`time | {name} | one request to an answer that comes at once | {once}`)
	end
end

if ONLY == nil or table.find(ONLY, "decode alone") then
	local HttpService = web.HttpService
	say(string.format("time | decode alone | one answer decoded, nothing checked | %.3f us", cost(function()
		return HttpService:JSONDecode(OK_BODY)
	end)))
end
for _, name in names do
	if ONLY == nil or table.find(ONLY, name) then
		local ok, err = pcall(run, name)
		if not ok then
			say(`web | {name} | the version stopped: {cut(tostring(err), 200)}`)
		end
	end
end
for _, line in said do
	print(line)
end
