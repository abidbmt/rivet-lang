-- When a tagged Instance is told of, and when that the tag itself came or went: behind all that waited then.
local CS = game:GetService("CollectionService")
local log = {}
local function a(name) local p = Instance.new("Part") p.Name = name p.Anchored = true return p end
CS:GetInstanceAddedSignal("t"):Connect(function(i) table.insert(log, "in " .. i.Name) end)
CS:GetInstanceRemovedSignal("t"):Connect(function(i) table.insert(log, "out " .. i.Name) end)
CS.TagAdded:Connect(function(t) table.insert(log, "tag+ " .. t) end)
CS.TagRemoved:Connect(function(t) table.insert(log, "tag- " .. t) end)
local e = Instance.new("BindableEvent")
e.Event:Connect(function(n) table.insert(log, "e" .. n) end)
local function told(name)
	task.wait() task.wait()
	print(name .. " = " .. table.concat(log, ", "))
	table.clear(log)
end
local home = Instance.new("Folder") home.Parent = workspace
local p, q = a("p"), a("q")
p.Parent, q.Parent = home, home
e:Fire(1) CS:AddTag(p, "t") e:Fire(2) CS:AddTag(q, "t") e:Fire(3)
told("two tagged")
e:Fire(1) CS:RemoveTag(p, "t") e:Fire(2) CS:RemoveTag(q, "t") e:Fire(3)
told("two untagged")
e:Fire(1) CS:AddTag(p, "t") e:Fire(2) CS:RemoveTag(p, "t") e:Fire(3)
told("on and off")
CS:AddTag(p, "t") told("on")
e:Fire(1) CS:RemoveTag(p, "t") e:Fire(2) CS:AddTag(p, "t") e:Fire(3)
told("off and on")
e:Fire(1) CS:AddTag(q, "t") e:Fire(2) CS:RemoveTag(p, "t") e:Fire(3) CS:RemoveTag(q, "t") e:Fire(4)
told("another on, both off")
CS:AddTag(p, "u") told("another tag")
e:Fire(1) CS:RemoveTag(p, "u") e:Fire(2) CS:AddTag(p, "v") e:Fire(3)
told("a third")
local loose = a("loose")
e:Fire(1) CS:AddTag(loose, "w") e:Fire(2) told("on one that is nowhere")
e:Fire(1) loose.Parent = home e:Fire(2) told("which comes in")
e:Fire(1) loose.Parent = nil e:Fire(2) told("and leaves")
e:Fire(1) loose.Parent = home e:Fire(2) loose.Parent = nil e:Fire(3) told("in and out")
CS:AddTag(p, "t") CS:AddTag(q, "t") told("both")
e:Fire(1) home:Destroy() e:Fire(2) told("their folder goes")
-- one who listens to nobody else
local h2 = Instance.new("Folder") h2.Parent = workspace
local r = a("r") r.Parent = h2
e:Fire(1) CS:AddTag(r, "alone") e:Fire(2) told("nobody hears its Instances")
e:Fire(1) CS:RemoveTag(r, "alone") e:Fire(2) told("nobody hears its Instances, off")
CS:GetInstanceAddedSignal("deep"):Connect(function(i)
	table.insert(log, "in " .. i.Name)
	e:Fire("inside")
	if i.Name == "r" then CS:AddTag(r, "from inside") end
end)
e:Fire(1) CS:AddTag(r, "deep") e:Fire(2) told("tagged by who hears")
h2:Destroy() told("end")
