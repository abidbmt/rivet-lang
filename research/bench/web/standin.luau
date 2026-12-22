-- STAND-IN for a web service and for HttpService's requests, for research/bench/web.luau only, off
-- Roblox and on it: no request leaves the machine. Each address's path names what the service
-- answers, the first time and after (`/busy` is a 429, then a 200), so every library meets the same
-- answers. It checks a request as Roblox does before sending one (research/bench/web.out, "Roblox
-- itself"): a header's value must be a string or a Secret, a GET or HEAD has no body, the address
-- starts with http. A Secret is a stand-in too: it prints as `Secret(name)`, as Roblox's docs show
-- (cloud-services/secrets.md), takes `AddPrefix` and `AddSuffix`, and stops when joined with `..`.
-- JSON is Roblox's own on Roblox, and Lute's json off it, with nulls left out as Roblox leaves them.
-- `real` is Roblox's HttpService on Roblox, and nil off it.
return function(Packages, real)
	local json = if __standin then require(Packages.LuteJson) else nil

	local SecretMeta = {}
	SecretMeta.__type = "Secret"
	SecretMeta.__index = SecretMeta
	SecretMeta.__tostring = function(self)
		return `Secret({rawget(self, "name")})`
	end
	SecretMeta.__concat = function()
		error("attempt to concatenate a Secret (stand-in)", 2)
	end
	local function secret(name: string, value: string)
		return setmetatable({ name = name, value = value }, SecretMeta)
	end
	function SecretMeta.AddPrefix(self, prefix: string)
		return secret(rawget(self, "name"), prefix .. rawget(self, "value"))
	end
	function SecretMeta.AddSuffix(self, suffix: string)
		return secret(rawget(self, "name"), rawget(self, "value") .. suffix)
	end
	local function isSecret(v)
		return getmetatable(v :: any) == SecretMeta
	end

	local function strip(v)
		if type(v) ~= "table" then
			return if json and v == json.null then nil else v
		end
		local out = {}
		for k, x in v do
			if type(k) == "string" or type(k) == "number" then
				out[k] = strip(x)
			end
		end
		return out
	end

	local OK = '{"name":"Ana","coins":12}'
	local JSON_HEADERS = { ["content-type"] = "application/json", ["content-range"] = "0-0/1" }
	local function answer(status: number, message: string, body: string, headers: { [string]: string }?)
		return { status = status, message = message, body = body, headers = headers or JSON_HEADERS }
	end
	-- What each path answers: the first answer, and every one after it.
	local script = {
		ok = { answer(200, "OK", OK) },
		missing = { answer(404, "Not Found", '{"error":"no such player"}') },
		busy = {
			answer(429, "Too Many Requests", '{"retry_after":2}', { ["content-type"] = "application/json", ["retry-after"] = "2" }),
			answer(200, "OK", OK),
		},
		["busy-capital"] = {
			answer(429, "Too Many Requests", '{"retry_after":2}', { ["Content-Type"] = "application/json", ["Retry-After"] = "2" }),
			answer(200, "OK", OK),
		},
		broken = { answer(503, "Service Unavailable", "upstream down", { ["content-type"] = "text/plain" }), answer(200, "OK", OK) },
		["not-json"] = { answer(200, "OK", "<html>busy</html>", { ["content-type"] = "text/html" }) },
		budget = { "Number of requests exceeded limit", answer(200, "OK", OK) },
		["cloud-budget"] = { "Number of Open Cloud requests exceeded limit", answer(200, "OK", OK) },
		timeout = { "HttpError: Timedout", answer(200, "OK", OK) },
		["wrong-type"] = { answer(200, "OK", '{"name":"Ana","coins":"12"}') },
		created = { answer(201, "Created", "", { ["content-type"] = "application/json" }) },
	}

	local web = {
		sent = {}, -- each request: { url, method, headers, body, at }
		count = {}, -- requests a path has had
		secret = secret,
		isSecret = isSecret,
	}

	local function reveal(v)
		return if isSecret(v) then rawget(v, "value") else v
	end
	local function pathOf(url: string): string
		return string.match(url, "^%a+://[^/]+/([^?]*)") or ""
	end

	local function send(options): any
		local url = options.Url
		if type(url) ~= "string" and not isSecret(url) then
			error("Url must be a string or a Secret (stand-in)", 0)
		end
		local text = reveal(url)
		if not string.match(text, "^https?://") then
			error("URL must be http", 0)
		end
		local method = string.upper(options.Method or "GET")
		if (method == "GET" or method == "HEAD") and options.Body ~= nil then
			error("Invalid request options, Body should be empty for 'GET' or 'HEAD' method", 0)
		end
		if isSecret(options.Body) then
			error("a Secret can't be in a request's body (stand-in; Roblox's docs: only the URL and headers)", 0)
		end
		for name, value in options.Headers or {} do
			if type(value) ~= "string" and not isSecret(value) then
				error(`Header {name} must have its value be a string or secret!`, 0)
			end
		end
		table.insert(web.sent, {
			url = text,
			method = method,
			headers = options.Headers or {},
			body = options.Body,
			at = time(),
		})
		local path = pathOf(text)
		local list = script[path] or script.ok
		web.count[path] = (web.count[path] or 0) + 1
		local a = list[math.min(web.count[path], #list)]
		if type(a) == "string" then
			error(a, 0)
		end
		local headers = table.clone(a.headers)
		local status, message, body = a.status, a.message, a.body
		-- PlayFab's servers, asked with X-ReportErrorAsSuccess, answer 200 and put the status and
		-- the answer in the body: `{"code":200,"status":"OK","data":{...}}`. A body that isn't JSON
		-- (a proxy's page) stays as it is.
		local playfab = (options.Headers or {})["X-ReportErrorAsSuccess"] == "true"
		if playfab and (body == "" or string.sub(body, 1, 1) == "{") then
			local ok = status >= 200 and status <= 299
			local data = if body == "" then "null" else body
			body = if ok
				then `\{"code":{status},"status":"{message}","data":{data}}`
				else `\{"code":{status},"status":"{message}","error":"{message}","errorMessage":{data}}`
			status, message = 200, "OK"
		end
		return {
			Success = status >= 200 and status <= 299,
			StatusCode = status,
			StatusMessage = message,
			Headers = headers,
			Body = body,
		}
	end

	local HttpService = {}
	HttpService.HttpEnabled = true
	function HttpService:RequestAsync(options)
		return send(options)
	end
	function HttpService:GetAsync(url, _nocache, headers)
		local r = send({ Url = url, Method = "GET", Headers = headers })
		if not r.Success then
			error(`HTTP {r.StatusCode} ({r.StatusMessage}) (stand-in)`, 0)
		end
		return r.Body
	end
	function HttpService:PostAsync(url, data, _contentType, _compress, headers)
		local r = send({ Url = url, Method = "POST", Body = data, Headers = headers })
		if not r.Success then
			error(`HTTP {r.StatusCode} ({r.StatusMessage}) (stand-in)`, 0)
		end
		return r.Body
	end
	function HttpService:JSONDecode(text: string)
		if real then
			return real:JSONDecode(text)
		end
		local ok, value = pcall(json.deserialize, text)
		if not ok then
			error("Can't parse JSON", 0)
		end
		return strip(value)
	end
	function HttpService:JSONEncode(value)
		if real then
			return real:JSONEncode(value)
		end
		return json.serialize(value)
	end
	function HttpService:UrlEncode(text: string)
		if real then
			return real:UrlEncode(text)
		end
		return (string.gsub(text, "[^%w%-_%.~]", function(c)
			return string.format("%%%02X", string.byte(c))
		end))
	end
	function HttpService:GenerateGUID(braces: boolean?)
		local id = string.format("%08X-0000-4000-8000-%012X", #web.sent, #web.sent)
		return if braces == false then id else `\{{id}\}`
	end
	function HttpService:GetSecret(key: string)
		return secret(key, "https://svc.test/ok")
	end
	web.HttpService = HttpService

	function web.reset()
		table.clear(web.sent)
		table.clear(web.count)
	end
	return web
end
