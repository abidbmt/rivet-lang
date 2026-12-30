-- What `Stats` and `GuiService` hold on Roblox's server from the start, and what a script can do with it.
local stats: any, gui: any = game:GetService("Stats"), game:GetService("GuiService")
local function ask(name: string, f)
	local r = table.pack(pcall(f))
	local out = {}
	for n = 2, r.n do
		local v = r[n]
		out[n - 1] = if type(v) == "table" then `\{{table.concat(v, "|")}\}` else `{typeof(v)} {v}`
	end
	print(`{string.gsub(name, " = ", ": ")} = {if r[1] then "" else "stops: "}{table.concat(out, ", ")}`)
end
local function names(i: Instance): { string }
	local out = {}
	for _, k in i:GetChildren() do
		table.insert(out, k.Name .. (if k.ClassName == "StatsItem" then "" else `:{k.ClassName}`))
	end
	return out
end
local function through(i: Instance, path: string)
	ask(path, function()
		return names(i)
	end)
	for _, k in i:GetChildren() do
		if #k:GetChildren() > 0 and k.Name ~= "Memory" then
			through(k, `{path}/{k.Name}`)
		end
	end
end
through(stats, "Stats")
local item: any = stats.PerformanceStats
ask("Memory", function() return names(item.Memory) end)
ask("its class", function() return item.ClassName, tostring(item), item:GetFullName(), item.Archivable, item:IsA("StatsItem") end)
ask("DisplayName", function() return item.DisplayName end)
ask("GetValue", function() return item:GetValue() end)
ask("GetValueString", function() return item:GetValueString() end)
ask("Parent", function() item.Parent = nil end)
ask("Name", function() item.Name = "x" end)
ask("a child", function() Instance.new("Folder").Parent = item return #item:GetChildren() end)
ask("Clone", function() return item:Clone() end)
ask("Destroy", function() item:Destroy() return item.Parent end)
ask("Stats:Clone", function() return stats:Clone() end)
ask("Stats:ClearAllChildren", function() stats:ClearAllChildren() return #stats:GetChildren() end)
ask("Instance.new", function() return Instance.new("StatsItem" :: any) end)
ask("nothing of this name", function() return stats:FindFirstChild("Nothing"), stats.Nothing end)
ask("Ping on the server", function() return stats.PerformanceStats:FindFirstChild("Ping"), stats.Network:FindFirstChild("ServerStatsItem") end)
ask("WaitForChild", function() return stats:WaitForChild("Network", 1) end)
ask("GuiService", function() return names(gui) end)
local hud: any = gui:FindFirstChildOfClass("ScreenshotHud")
ask("ScreenshotHud", function() return hud, hud:GetFullName(), hud.Archivable end)
for _, key in { "Visible", "CloseButtonPosition", "CloseWhenScreenshotTaken", "CameraButtonIcon", "CameraButtonPosition", "ExperienceNameOverlayEnabled", "UsernameOverlayEnabled", "OverlayFont", "HidePlayerGui", "HideCoreGuiForCaptures" } do
	ask(`ScreenshotHud.{key}`, function() return hud[key] end)
end
ask("ScreenshotHud.Visible = true", function() hud.Visible = true return hud.Visible end)
ask("ScreenshotHud.Parent", function() hud.Parent = nil end)
ask("Instance.new ScreenshotHud", function() return Instance.new("ScreenshotHud" :: any) end)
