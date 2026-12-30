-- Ten small things that a game like ours does, by somebody who hasn't read the stand-in.
local g: any = game
ask("m01 round of a team", function()
	return log(function(say)
		local score = new("Folder", workspace, "Score"); local a: any = new("IntValue", score, "A"); local n: any = new("NumberValue", score, "N")
		a.Changed:Connect(function(v) say("A" .. v) end); n.Changed:Connect(function(v) say("N" .. v) end); a:GetPropertyChangedSignal("Value"):Connect(function() say("p" .. a.Value) end)
		a.Value = 2.7; a.Value = 3; a.Value = 3; a.Value = -2.5; n.Value = 0.1 + 0.2; n.Value = 0.3; a.Value += 1
	end)
end)
ask("m02 a door that is opened twice", function()
	return log(function(say)
		local door = part(V(0, 3000, 0)); local open = false; local closing: any = nil
		local function use(who) if open then say(who .. " closed"); open = false; if closing then task.cancel(closing); say(coroutine.status(closing)); closing = nil end else open = true; say(who .. " opened"); closing = task.delay(0.15, function() open = false; closing = nil; say("by itself") end) end end
		door:SetAttribute("Used", 0); door.AttributeChanged:Connect(function(k) say(k .. "=" .. tostring(door:GetAttribute(k))) end)
		use("Ana"); door:SetAttribute("Used", 1); use("Ben"); door:SetAttribute("Used", 1); use("Ana"); task.wait(0.25); door:SetAttribute("Used", nil); say(next(door:GetAttributes()) == nil)
	end)
end)
ask("m03 a shield before damage", function()
	return log(function(say)
		local m = new("Model", workspace, "Man"); local h: any = Instance.new("Humanoid"); h.Parent = m; h.HealthChanged:Connect(function(v) say("h" .. v) end)
		h.MaxHealth = 150; h.Health = 150; h.MaxHealth = 80; say(h.Health); local f = new("ForceField", m); h:TakeDamage(30); say(h.Health); h.Health -= 10; say(h.Health); f:Destroy(); h:TakeDamage(-20); say(h.Health); h:TakeDamage(500); say(h.Health); h.Health = 1000; say(h.Health)
	end)
end)
ask("m04 a bullet through what", function()
	local f = new("Folder", workspace, "Range"); local out = {}
	local glass = part(V(0, 3000, -10), V(8, 8, 1), f, "Glass"); glass.CanCollide = false; glass.Transparency = 1; local bush = part(V(0, 3000, -20), V(8, 8, 1), f, "Bush"); bush.CanQuery = false; local wall = part(V(0, 3000, -30), V(8, 8, 1), f, "Wall"); wall.CanCollide = true
	local ghost = part(V(0, 3000, -15), V(8, 8, 1), f, "Ghost"); ghost.CanCollide = false; ghost.CanQuery = false; ghost.CanTouch = false
	local p: any = RaycastParams.new(); local function shot(from, way, with) local r = workspace:Raycast(from, way, with); table.insert(out, if r then `{r.Instance.Name}@{num(r.Distance)}` else "none") end
	shot(V(0, 3000, 0), V(0, 0, -100)); p.RespectCanCollide = true; shot(V(0, 3000, 0), V(0, 0, -100), p); p.RespectCanCollide = false; p.FilterDescendantsInstances = { glass }; shot(V(0, 3000, 0), V(0, 0, -100), p); p.FilterType = Enum.RaycastFilterType.Include; shot(V(0, 3000, 0), V(0, 0, -100), p); p.FilterDescendantsInstances = {}; shot(V(0, 3000, 0), V(0, 0, -100), p)
	shot(V(0, 3000, -10), V(0, 0, -100)); shot(V(0, 3000, 0), V(0, 0, -9.5)); shot(V(0, 3000, 0), V(0, 0, -9.4)); shot(V(0, 3000, 0), V(0, 0, 0)); p.FilterDescendantsInstances = { f }; p:AddToFilter(workspace); shot(V(0, 3004, 0), V(0, 0, -100), p); return table.concat(out, " ")
end)
ask("m05 a truck of parts", function()
	local m: any = new("Model", workspace, "Truck"); local body = part(V(0, 3000, 0), V(6, 2, 12), m, "Body"); local wheel = part(V(3, 2999, 4), V(1, 2, 2), m, "Wheel"); local out = {}
	table.insert(out, show(m:GetPivot())); m.PrimaryPart = body; m:PivotTo(C(10, 3000, 0) * A(0, math.pi / 2, 0)); table.insert(out, show(wheel.Position)); local box, size = m:GetBoundingBox(); table.insert(out, show(box) .. show(size)); m:ScaleTo(0.5); table.insert(out, show(wheel.Position) .. show(wheel.Size)); body:Destroy(); table.insert(out, tostring(m.PrimaryPart)); table.insert(out, show(m:GetPivot())); m:MoveTo(V(0, 3050, 0)); table.insert(out, show(wheel.Position)); return table.concat(out, " / ")
end)
ask("m06 orders through a bindable", function()
	return log(function(say)
		local f: any = Instance.new("BindableFunction"); local e: any = Instance.new("BindableEvent"); local mt = setmetatable({ 1, 2, name = "x" }, { __index = { late = 5 } })
		f.OnInvoke = function(t, ...) t.seen = true; return #t, t.name, t.late, select("#", ...) end
		say(f:Invoke({ 1, 2, 3 })); local a, b, c, d = f:Invoke(mt, nil, nil); say(`{a} {b} {c} {d}`); say(mt.seen)
		say((pcall(f.Invoke, f, "text"))); f.OnInvoke = function() error("no such order") end; say(select(2, pcall(function() return f:Invoke() end)))
		e.Event:Connect(function(t) local k = {}; for x in t do table.insert(k, typeof(x)) end; table.sort(k); say(table.concat(k, "+")) end); e:Fire({ [1] = "a", b = "c" }); e:Fire({ [1.5] = 1 }); e:Fire({ [workspace] = 1 }); e:Fire({ 1, nil, 3 })
	end)
end)
ask("m07 who is nearest first", function()
	local men = {}; local r = Random.new(11); for i = 1, 12 do men[i] = { name = string.char(64 + i), far = r:NextInteger(1, 4), hp = r:NextNumber(0, 100) } end
	table.sort(men, function(a, b) return a.far < b.far end); local first = {}; for i, m in men do first[i] = m.name .. m.far end
	table.sort(men, function(a, b) if a.far ~= b.far then return a.far > b.far end; return a.hp < b.hp end); local second = {}; for i, m in men do second[i] = m.name end
	local bad = pcall(table.sort, { 3, 1, 2, 5, 4, 9, 8 }, function() return true end); r:Shuffle(men); local third = {}; for i, m in men do third[i] = m.name end
	return table.concat(first, ""), table.concat(second), bad, table.concat(third), r:NextUnitVector()
end)
ask("m08 a crate that is cleared away", function()
	return log(function(say)
		local crate: any = part(V(0, 3000, 0), nil, nil, "Crate"); local inside: any = new("Folder", crate, "Inside"); local gone: any = new("ObjectValue", workspace, "Points"); gone.Value = crate
		crate.Destroying:Connect(function() say("destroying " .. tostring(crate.Parent)) end); crate.AncestryChanged:Connect(function(c, p) say(c.Name .. ">" .. tostring(p)) end); inside.AncestryChanged:Connect(function(c, p) say("in " .. c.Name .. ">" .. tostring(p)) end); workspace.ChildRemoved:Connect(function(c) if c == crate then say("removed") end end)
		local kept = crate.Changed:Connect(function(k) say("c " .. k) end); Debris:AddItem(crate, 0.1); Debris:AddItem(crate, 5); task.wait(0.3); say(crate.Parent == nil); crate:Destroy(); say(kept.Connected); say(gone.Value == crate); say(pcall(function() crate.Parent = workspace end)); say(#crate:GetChildren())
	end, 0.3)
end)
ask("m09 what is written on the wall", function()
	return string.format("%02d:%02d", 3, 7.0), string.format("%5.1f|%-6s|%+d", 2.25, "ab", 4), ("a,,b,"):split(","), (string.gsub("Hold the farm for 3 minutes", "%a+", { farm = "barn", Hold = false })), string.gsub("x  y   z", "%s+", " "), ("%d%%"):format(50), tostring(1e15), tostring(1e16), tostring(0.1), tostring(-0), tostring(1 / 3), string.rep("ab", 3, "-"), ("Ünï"):len(), utf8.len("Ünï"), ("abc"):sub(-2, -1), tonumber("0x1F"), tonumber(" 12 "), tonumber("1e3"), tonumber("12a"), tonumber("z", 36), ("%s"):format(nil :: any), table.concat({ 1, 2.5, "x" }, ";"), os.date("!%H:%M %A", 90000), os.date("!*t", 90000).yday
end)
ask("m10 a save that two write", function()
	local s: any = g:GetService("DataStoreService"):GetDataStore("StandinAsk" .. tostring(math.random(1, 1e9))); local out = {}
	local function try(...) local r = table.pack(pcall(...)); local t = {}; for i = 1, r.n do t[i] = show(r[i]) end; table.insert(out, table.concat(t, " ")) end
	try(function() return s:GetAsync("a") end); try(function() return typeof(s:SetAsync("a", { coins = 5, items = { "gun" } })) end); try(function() return s:UpdateAsync("a", function(old) old.coins += 1; return old end).coins end); try(function() return s:UpdateAsync("a", function() return nil end) end); try(function() return s:GetAsync("a").coins end); try(function() return s:IncrementAsync("n", 2.5) end); try(function() return s:IncrementAsync("n", 3) end); try(function() return s:IncrementAsync("a", 1) end); try(function() return s:SetAsync("b", { [1] = 1, x = 2 }) end); try(function() return s:SetAsync("c", V(1, 2, 3)) end); try(function() return s:RemoveAsync("a") end); try(function() return s:GetAsync("a") end); try(function() return s:SetAsync("", 1) end)
	return table.concat(out, " / ")
end)
ask("m11 what is written on the wall", function()
	return string.format("%02d:%02d", 3, 7.0), string.format("%5.1f|%-6s|%+d", 2.25, "ab", 4), ("a,,b,"):split(","), (string.gsub("Hold the farm for 3 minutes", "%a+", { farm = "barn", Hold = false })), string.gsub("x  y   z", "%s+", " "), ("%d%%"):format(50), tostring(1e15), tostring(1e16), tostring(0.1), tostring(-0), tostring(1 / 3), string.rep("ab", 3, "-"), ("Ünï"):len(), utf8.len("Ünï"), ("abc"):sub(-2, -1), tonumber("0x1F"), tonumber(" 12 "), tonumber("1e3"), tonumber("12a"), tonumber("z", 36), select(2, pcall(function() return ("%s"):format(nil :: any) end)), table.concat({ 1, 2.5, "x" }, ";"), os.date("!%H:%M %A", 90000), os.date("!*t", 90000).yday
end)
