--!optimize 2
--!nocheck
-- `HttpService:JSONEncode` and `JSONDecode`, letter for letter as Roblox's (0.751, `tests/standin/json.luau`). Roblox
-- writes a number with RapidJSON, whose digits come from Florian Loitsch's Grisu2 ("Printing Floating-Point Numbers
-- Quickly and Accurately with Integers", 2010): nearly always the fewest that give the number again, and now and then
-- one more or another last one, such as `0.1 + 0.2`'s 0.30000000000000007. So the same steps are taken here.
return function(fail: (string) -> never, gap: (string) -> never, typeof: (any) -> string, key_of: (any) -> string, own_sources: { [string]: boolean })
	own_sources[debug.info(1, "s")] = true
	-- A whole number of 64 bits is two of 32, high and low, since one of Luau's holds 53.
	local T32 = 4294967296
	-- The high 64 bits of a product, rounded.
	local function times(ah: number, al: number, bh: number, bl: number): (number, number)
		-- Parts of 16 bits, so nothing passes 2^53.
		local a = { al % 65536, al // 65536, ah % 65536, ah // 65536 }
		local b = { bl % 65536, bl // 65536, bh % 65536, bh // 65536 }
		local out = { 0, 0, 0, 0, 0, 0, 0, 0 }
		for i = 1, 4 do
			local over = 0
			for j = 1, 4 do
				local sum = a[i] * b[j] + out[i + j - 1] + over
				out[i + j - 1] = sum % 65536
				over = sum // 65536
			end
			out[i + 4] = over
		end
		local lo = out[5] + out[6] * 65536 + (if out[4] >= 32768 then 1 else 0)
		return (out[7] + out[8] * 65536 + lo // T32) % T32, lo % T32
	end
	local function minus(ah: number, al: number, bh: number, bl: number): (number, number)
		local lo = al - bl
		return (ah - bh - (if lo < 0 then 1 else 0)) % T32, lo % T32
	end
	local function plus(ah: number, al: number, bh: number, bl: number): (number, number)
		local lo = al + bl
		return (ah + bh + lo // T32) % T32, lo % T32
	end
	local function less(ah: number, al: number, bh: number, bl: number): boolean
		return ah < bh or ah == bh and al < bl
	end
	local function by_ten(h: number, l: number): (number, number)
		local lo = l * 10
		return (h * 10 + lo // T32) % T32, lo % T32
	end
	-- 10 to -348, -340 and so on to 340, the first 64 bits of each.
	local POWERS = "fa8fd5a0081c0288baaee17fa23ebf768b16fb203055ac76cf42894a5dce35ea9a6bb0aa55653b2de61acf033d1a45dfab70fe17c79ac6caff77b1fcbebcdc4f"
		.. "be5691ef416bd60c8dd01fad907ffc3cd3515c2831559a839d71ac8fada6c9b5ea9c227723ee8bcbaecc49914078536d823c12795db6ce57c21094364dfb5637"
		.. "9096ea6f3848984fd77485cb25823ac7a086cfcd97bf97f4ef340a98172aace5b23867fb2a35b28e84c8d4dfd2c63f3bc5dd44271ad3cdba936b9fcebb25c996"
		.. "dbac6c247d62a584a3ab66580d5fdaf6f3e2f893dec3f126b5b5ada8aaff80b887625f056c7c4a8bc9bcff6034c13053964e858c91ba2655dff9772470297ebd"
		.. "a6dfbd9fb8e5b88ff8a95fcf88747d94b94470938fa89bcf8a08f0f8bf0f156bcdb02555653131b6993fe2c6d07b7face45c10c42a2b3b06aa242499697392d3"
		.. "fd87b5f28300ca0ebce5086492111aeb8cbccc096f5088ccd1b71758e219652c9c40000000000000e8d4a51000000000ad78ebc5ac620000813f3978f8940984"
		.. "c097ce7bc90715b38f7e32ce7bea5c70d5d238a4abe980689f4f2726179a2245ed63a231d4c4fb27b0de65388cc8ada883c7088e1aab65dbc45d1df942711d9a"
		.. "924d692ca61be758da01ee641a708deaa26da3999aef774af209787bb47d6b85b454e4a179dd1877865b86925b9bc5c2c83553c5c8965d3d952ab45cfa97a0b3"
		.. "de469fbd99a05fe3a59bc234db398c25f6c69a72a3989f5cb7dcbf5354e9bece88fcf317f22241e2cc20ce9bd35c78a598165af37b2153dfe2a0b5dc971f303a"
		.. "a8d9d1535ce3b396fb9b7cd9a4a7443cbb764c4ca7a444108bab8eefb6409c1ad01fef10a657842c9b10a4e5e9913129e7109bfba19c0c9dac2820d9623bf429"
		.. "80444b5e7aa7cf85bf21e44003acdd2d8e679c2f5e44ff8fd433179d9c8cb8419e19db92b4e31ba9eb96bf6ebadf77d9af87023b9bf0ee6b"

	-- A number's digits, and how many zeros follow them.
	local function grisu(value: number): (string, number)
		local m, e = math.frexp(value) -- value = m * 2^e, m from 0.5 to 1
		local bits = m * 9007199254740992 -- 53 of them
		e -= 53
		if e < -1074 then -- below the smallest usual number there are fewer
			bits *= 2 ^ (e + 1074)
			e = -1074
		end
		-- The number and both its borders, each with 64 bits: halfway to the next one, and to the one before.
		local function full(f: number, fe: number): (number, number, number)
			local _, long = math.frexp(f)
			local up = 64 - long
			local whole = f * 2 ^ math.min(up, 11) -- still exact, below 2^64
			local h, l = whole // T32, whole % T32
			for _ = 12, up do
				h, l = (h * 2 + l // 2147483648) % T32, l * 2 % T32
			end
			return h, l, fe - up
		end
		local vh, vl, ve = full(bits, e)
		-- Twice the number and one more has 54 bits, so half a step is added to what is shifted already.
		local function border(up: boolean): (number, number, number)
			local h, l, be = full(bits, e)
			local step = 2 ^ (e - be - 1) -- half a step, in units of 2^be: a power of two below 2^63
			if up then
				h, l = h + step // T32, l + step % T32
				h, l = h + l // T32, l % T32
				if h >= T32 then
					-- One bit more: all go down by one.
					l = l // 2 + (h % 2) * 2147483648
					h //= 2
					be += 1
				end
			else
				if bits == 4503599627370496 then
					step /= 2 -- the one before is only half as far
				end
				h, l = minus(h, l, step // T32, step % T32)
			end
			return h, l, be
		end
		local ph, pl, pe = border(true)
		local mh, ml, me = border(false)
		-- The lower border in the units of the upper one.
		for _ = pe, me - 1 do
			mh, ml = (mh * 2 + ml // 2147483648) % T32, ml * 2 % T32
		end
		for _ = me, pe - 1 do
			ml = ml // 2 + (mh % 2) * 2147483648
			mh //= 2
		end
		local k = math.ceil((-61 - pe) * 0.30102999566398114 + 347)
		local index = k // 8 + 1
		local K = 348 - index * 8
		local ch, cl = tonumber(string.sub(POWERS, index * 16 + 1, index * 16 + 8), 16), tonumber(string.sub(POWERS, index * 16 + 9, index * 16 + 16), 16)
		local ce = math.floor((-348 + index * 8) * math.log(10, 2)) - 63
		vh, vl = times(vh, vl, ch, cl)
		ph, pl = times(ph, pl, ch, cl)
		mh, ml = times(mh, ml, ch, cl)
		mh, ml = plus(mh, ml, 0, 1)
		ph, pl = minus(ph, pl, 0, 1)
		local dh, dl = minus(ph, pl, mh, ml)
		local wh, wl = minus(ph, pl, vh, vl)

		local down = -(pe + ce + 64) -- the point is this many bits from the right, 32 to 60
		local out: { number } = {}
		-- Takes the last digit down while that comes nearer to the number.
		local function round(rh: number, rl: number, th: number, tl: number, gh: number, gl: number)
			while less(rh, rl, gh, gl) do
				local ah, al = minus(dh, dl, rh, rl)
				if less(ah, al, th, tl) then
					return
				end
				local nh, nl = plus(rh, rl, th, tl)
				if not less(nh, nl, gh, gl) then
					local bh, bl = minus(gh, gl, rh, rl)
					local xh, xl = minus(nh, nl, gh, gl)
					if not less(xh, xl, bh, bl) then
						return
					end
				end
				out[#out] -= 1
				rh, rl = nh, nl
			end
		end
		local up = 2 ^ (down - 32)
		local p1 = ph // up -- before the point
		local rh, rl = ph % up, pl -- behind it
		local digits = #string.format("%d", p1)
		while digits > 0 do
			digits -= 1
			local ten = 10 ^ digits
			local d = p1 // ten
			p1 %= ten
			if d > 0 or #out > 0 then
				table.insert(out, d)
			end
			local th = p1 * up + rh
			if not less(dh, dl, th, rl) then
				round(th, rl, ten * up, 0, wh, wl)
				return table.concat(out), K + digits
			end
		end
		local far = 0
		while true do
			rh, rl = by_ten(rh, rl)
			dh, dl = by_ten(dh, dl)
			local d = rh // up
			if d > 0 or #out > 0 then
				table.insert(out, d)
			end
			rh %= up
			far += 1
			if less(rh, rl, dh, dl) then
				-- The number itself moves along too, as RapidJSON does it: up to eight digits, and past them not at all.
				local gh, gl = 0, 0
				if far < 9 then
					gh, gl = wh, wl
					for _ = 1, far do
						gh, gl = by_ten(gh, gl)
					end
				end
				round(rh, rl, up, 0, gh, gl)
				return table.concat(out), K - far
			end
		end
	end

	local function number_text(v: number): string
		if v ~= v then
			return '{"m":null,"t":"numeric","v":"nan"}'
		elseif math.abs(v) == math.huge then
			return if v > 0 then '{"m":null,"t":"numeric","v":"inf"}' else '{"m":null,"t":"numeric","v":"-inf"}'
		elseif v ~= 0 and math.abs(v) < 2.2250738585072014e-308 then
			return tostring(v) -- too small to work with: it would come out as 0
		elseif v % 1 == 0 and math.abs(v) < 9007199254740992 then
			return if v == 0 and 1 / v < 0 then "-0" else string.format("%d", v)
		end
		local digits, zeros = grisu(math.abs(v))
		local long = #digits
		local point = long + zeros -- where it stands, from the first digit
		local text
		if zeros >= 0 and point <= 21 then
			text = digits .. string.rep("0", zeros)
		elseif point > 0 and point <= 21 then
			text = `{string.sub(digits, 1, point)}.{string.sub(digits, point + 1)}`
		elseif point > -6 and point <= 0 then
			text = `0.{string.rep("0", -point)}{digits}`
		elseif long == 1 then
			text = `{digits}e{point - 1}`
		else
			text = `{string.sub(digits, 1, 1)}.{string.sub(digits, 2)}e{point - 1}`
		end
		return if v < 0 then "-" .. text else text
	end

	local OUT = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t", ["\r"] = "\\r", ["\b"] = "\\b", ["\f"] = "\\f" }
	local IN = { n = "\n", t = "\t", r = "\r", b = "\b", f = "\f", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }
	local BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local function text_of(s: string): string
		if utf8.len(s) == nil then
			fail("Can't convert to JSON")
		end
		return '"' .. string.gsub(s, '[%z\1-\31"\\]', function(c)
			return OUT[c] or string.format("\\u%04X", string.byte(c))
		end) .. '"'
	end
	local function base64(b: buffer): string
		local out = {}
		for at = 0, buffer.len(b) - 1, 3 do
			local left = buffer.len(b) - at
			local x = buffer.readu8(b, at) * 65536 + (if left > 1 then buffer.readu8(b, at + 1) * 256 else 0) + (if left > 2 then buffer.readu8(b, at + 2) else 0)
			for k = 1, 4 do
				local sixth = x // 64 ^ (4 - k) % 64 + 1
				table.insert(out, if k <= left + 1 then string.sub(BASE64, sixth, sixth) else "=")
			end
		end
		return table.concat(out)
	end
	-- A key of a table that is no list, as text: a number is cut to a whole one of 64 bits.
	local function named(key: any): string
		if type(key) == "string" then
			return key
		elseif type(key) ~= "number" then
			return key_of(key)
		end
		return if math.abs(key) >= 9223372036854775808 then "-9223372036854775808" else string.format("%d", if key < 0 then math.ceil(key) else math.floor(key))
	end
	-- A table with anything at 1, and as far as Luau counts it, is a list, and what else is in it is left out.
	local function encode(v: any, inside: { [any]: boolean }, deep: number): string
		local t = type(v)
		if t == "string" then
			return text_of(v)
		elseif t == "number" then
			return number_text(v)
		elseif t == "boolean" then
			return tostring(v)
		elseif t == "buffer" then
			return `\{"m":null,"t":"buffer","base64":"{base64(v)}"}`
		elseif typeof(v) ~= "table" then
			return "null" -- whatever JSON has no word for
		elseif deep > 300 then
			fail("Max lua stack size reached")
		elseif inside[v] then
			fail("tables cannot be cyclic")
		end
		inside[v] = true
		local parts, list = {}, #v > 0
		if list then
			for k = 1, #v do
				table.insert(parts, encode(v[k], inside, deep + 1))
			end
		else
			for key, item in v do
				local its = named(key)
				if next(v) == nil then
					fail("invalid key to 'next'") -- its name emptied the table
				end
				table.insert(parts, `{text_of(its)}:{encode(item, inside, deep + 1)}`)
			end
		end
		inside[v] = nil
		if list or #parts == 0 then
			return `[{table.concat(parts, ",")}]`
		end
		return `\{{table.concat(parts, ",")}}`
	end

	-- A list as long as it was, also with nothing at some places, so that `#` gives what it does on Roblox.
	local function listed(items: { any }, n: number): { any }
		local out = table.create(n)
		for k = 1, n do
			out[k] = items[k]
		end
		return out
	end

	-- What Roblox writes for a number JSON has none for, and for a buffer: an object whose first `m` is null. Of a name that
	-- stands there twice the first one counts.
	local function meant(v: { [string]: any }): any
		if v.t == "numeric" then
			return if v.v == "nan" then -(0 / 0) elseif v.v == "inf" then math.huge elseif v.v == "-inf" then -math.huge else fail("Unknown numeric value")
		elseif v.t ~= "buffer" then
			return fail("Unknown engine type")
		elseif type(v.base64) ~= "string" then
			return fail("invalid buffer node")
		end
		local four = #v.base64 // 4
		if #v.base64 % 4 ~= 0 or string.find(v.base64, "^[%w+/]*=?=?$") == nil then
			fail("invalid base64 data")
		end
		local bytes, held, bits = table.create(four * 3), 0, 0
		for c in string.gmatch(v.base64, "[^=]") do
			held = held * 64 + string.find(BASE64, c, 1, true) :: number - 1
			bits += 6
			if bits >= 8 then
				bits -= 8
				table.insert(bytes, string.char(held // 2 ^ bits))
				held %= 2 ^ bits
			end
		end
		return buffer.fromstring(table.concat(bytes))
	end
	local NONE = {}
	local function decode(s: string): any
		local at = 1
		local function skip()
			at = string.find(s, "[^ \n\r\t]", at) or #s + 1
		end
		local function bad(): never
			return fail("Can't parse JSON")
		end
		local function text(): string
			local out = {}
			at += 1
			while true do
				local from, to = string.find(s, '^[^"\\%z\1-\31]+', at)
				if from then
					table.insert(out, string.sub(s, from, to))
					at = to :: number + 1
				end
				local c = string.sub(s, at, at)
				if c == '"' then
					at += 1
					return table.concat(out)
				elseif c ~= "\\" then
					bad()
				end
				local e = string.sub(s, at + 1, at + 1)
				at += 2
				if e == "u" then
					local function four(): number
						local hex = string.match(s, "^%x%x%x%x", at)
						at += 4
						return if hex then tonumber(hex, 16) :: number else bad()
					end
					local code = four()
					if code >= 0xDC00 and code < 0xE000 then
						bad()
					elseif code >= 0xD800 and code < 0xDC00 then
						if string.sub(s, at, at + 1) ~= "\\u" then
							bad()
						end
						at += 2
						local low = four()
						if low < 0xDC00 or low >= 0xE000 then
							bad()
						end
						code = 0x10000 + (code - 0xD800) * 0x400 + (low - 0xDC00)
					end
					table.insert(out, utf8.char(code))
				else
					table.insert(out, IN[e] or bad())
				end
			end
		end
		-- Roblox first reads all of it, down to 1,024 in each other, and makes tables of it then, down to 400.
		local too_deep = false
		local function value(deep: number): any
			skip()
			local c = string.sub(s, at, at)
			if c == '"' then
				return text()
			elseif c == "{" or c == "[" then
				local out: any, close, items = {}, if c == "{" then "}" else "]", {}
				local n, first = 0, {}
				at += 1
				skip()
				if deep > 1024 then
					bad()
				elseif string.sub(s, at, at) == close then
					at += 1
					return out
				elseif deep > 400 then
					too_deep = true
				end
				while true do
					if c == "{" then
						skip()
						if string.sub(s, at, at) ~= '"' then
							bad()
						end
						local key = text()
						skip()
						if string.sub(s, at, at) ~= ":" then
							bad()
						end
						at += 1
						local it = value(deep + 1)
						if it ~= nil then
							out[key] = it -- a null leaves what stood there before
						end
						if first[key] == nil then
							first[key] = if it == nil then NONE else it
						end
					else
						n += 1
						items[n] = value(deep + 1)
					end
					skip()
					local d = string.sub(s, at, at)
					at += 1
					if d == close then
						return if c == "[" then listed(items, n) elseif first.m == NONE and not too_deep then meant(first) else out
					elseif d ~= "," then
						bad()
					end
				end
			end
			local word = string.match(s, "^%a+", at)
			if word == "true" or word == "false" or word == "null" then
				at += #word
				return if word == "null" then nil else word == "true"
			end
			local whole = string.match(s, "^%-?%d+", at) or bad()
			if string.find(whole, "^%-?0%d") then
				bad()
			end
			at += #whole
			local part = string.match(s, "^%.%d+", at) or ""
			at += #part
			local power = string.match(s, "^[eE][%+%-]?%d+", at) or ""
			at += #power
			local n = tonumber(whole .. part .. power) :: number
			if math.abs(n) == math.huge then
				bad()
			end
			return if n == 0 and part == "" and power == "" then 0 else n
		end
		local out = value(1)
		skip()
		if at <= #s then
			bad()
		elseif too_deep then
			fail("WebParser conversion stack overflow")
		end
		return out
	end

	-- What a data store keeps of a value, which is what it gives back: a copy, or Roblox's error. `inside` is what the
	-- error calls it when the fault is in a table, or empty for what `UpdateAsync` was given.
	local CALLED = { CFrame = "CoordinateFrame", EnumItem = "token", ["function"] = "Function", BrickColor = "int", Rect = "Rect2D", InstanceHandle = "InstanceRef" }
	local function stored(v: any, said: string?): any
		local above = {}
		local function copied(x: any, name: string?): any
			local t = typeof(x)
			if t == "nil" or t == "number" or t == "boolean" or t == "string" and utf8.len(x) ~= nil then
				return x
			elseif t == "thread" then
				return nil
			elseif t == "buffer" then
				local out = buffer.create(buffer.len(x))
				buffer.copy(out, 0, x)
				return out
			elseif t == "Enum" then
				gap("can't say what a data store keeps of an `Enum`")
			elseif t ~= "table" then
				error(`104: Cannot store {name or CALLED[t] or t} in data store. Data stores can only accept valid UTF-8 characters.`, 0)
			elseif above[x] then
				fail("tables cannot be cyclic")
			end
			above[x] = true
			local out = table.create(#x)
			local inner = name or if #x > 0 then "Array" else "Dictionary"
			if #x > 0 then
				for k = 1, #x do
					out[k] = copied(x[k], inner)
				end
			else
				for k, item in x do
					out[named(k)] = copied(item, inner)
				end
			end
			above[x] = nil
			return out
		end
		local out = copied(v, said)
		if (type(out) == "string" or type(out) == "table") and #encode(out, {}, 1) > 4194304 then
			error("105: Serialized value exceeds 4MB limit.", 0)
		end
		return out
	end
	return {
		stored = stored,
		encode = function(v: any): string
			return encode(v, {}, 1)
		end,
		decode = decode,
	}
end
