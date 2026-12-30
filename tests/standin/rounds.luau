-- What a tween does frame by frame: where each of its rounds begins and ends, where it rests, and from where it goes on when
-- something else moved what it moves. `+` and `-`: it moved up or down. `.`: it didn't. Then the first two letters of its state.
local function frames(c: { any }, poke: { [number]: number }?): string
	local v = Instance.new("NumberValue")
	local t = TS:Create(v, TweenInfo.new(c[1], Enum.EasingStyle.Linear, Enum.EasingDirection.In, c[2], c[3], c[4]), { Value = 1 })
	local out, done, k, last = {}, false, 0, 0
	local w = RS.Heartbeat:Connect(function()
		k += 1
		if k <= 45 then table.insert(out, (if v.Value > last then "+" elseif v.Value < last then "-" else ".") .. (if v.Value == 1 then "1" elseif v.Value == 0 then "0" else "") .. string.sub(t.PlaybackState.Name, 1, 2)) end
		if poke and poke[k] then v.Value = poke[k]; table.insert(out, "poked") end
		last = v.Value
	end)
	t.Completed:Connect(function() table.insert(out, "done"); done = true end)
	t:Play(); table.insert(out, t.PlaybackState.Name)
	local n = 0
	while not done and n < 60 do task.wait(); n += 1 end
	w:Disconnect(); if not done then t:Cancel() end
	return table.concat(out, " ")
end
for _, c in {
	{ 0.11, 0, false, 0 }, { 0.11, 1, false, 0.04 }, { 0.07, 1, true, 0.025 }, { 0.07, 1, false, 0 }, { 0.07, 2, true, 0 }, { 0, 0, false, 0 }, { 0, 0, false, 0.04 }, { 0, 2, false, 0 }, { 0, 2, false, 0.02 },
	{ 0, 1, true, 0.02 }, { 0, 2, true, 0 }, { 0.01, 3, false, 0 }, { 0.01, 3, true, 0 }, { 0.01, 2, false, 0.01 }, { 0, -1, false, 0 }, { 0.04, -1, false, 0.04 }, { 0.04, -1, true, 0 }, { 0.11, 0, true, 0.09 },
} do
	ask(`rounds {c[1]} {c[2]} {c[3]} {c[4]}`, function() return frames(c) end)
end
for k = 1, 5 do ask(`moved by another in frame {k}`, function() return frames({ 0.11, 0, false, 0.04 }, { [k] = 0.5 }) end) end
for k = 5, 10 do
	ask(`moved by another in frame {k} of two rounds`, function() return frames({ 0.045, 1, false, 0.04 }, { [k] = 0.5 }) end)
	ask(`moved by another in frame {k + 3} of two rounds back and forth`, function() return frames({ 0.045, 1, true, 0.04 }, { [k + 3] = 0.5 }) end)
end
for _, when in { 1, 2, 3, 4, 6, 8, 9, 11 } do
	ask(`paused after {when} frames and played again`, function()
		local v = Instance.new("NumberValue")
		local t = TS:Create(v, TweenInfo.new(0.045, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 1, false, 0.04), { Value = 1 })
		local out, k = {}, 0
		local w; w = RS.Heartbeat:Connect(function()
			k += 1
			if k == when then t:Pause(); table.insert(out, "paused") elseif k == when + 3 then t:Play(); table.insert(out, "on") end
			table.insert(out, (if v.Value == 0 then "0" elseif v.Value == 1 then "1" else "m") .. string.sub(t.PlaybackState.Name, 1, 2))
		end)
		t:Play(); task.wait(0.5); w:Disconnect()
		return table.concat(out, " ", 1, math.min(#out, 26))
	end)
end
