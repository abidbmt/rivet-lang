-- Which side a RemoteFunction's callback is for, in the game's tree and outside it.
local f = Instance.new("RemoteFunction")
for _, v in { function() end, 5, "a" } :: { any } do print("client invoke", typeof(v), pcall(function() (f :: any).OnClientInvoke = v end)) end
print("client invoke nil", pcall(function() (f :: any).OnClientInvoke = nil end))
print("client invoke read", pcall(function() return (f :: any).OnClientInvoke end))
print("server invoke read", pcall(function() return (f :: any).OnServerInvoke end))
for _, v in { 5, "a", workspace, {} } :: { any } do print("server invoke", typeof(v), pcall(function() (f :: any).OnServerInvoke = v end)) end
local r = Instance.new("RemoteFunction"); r.OnClientInvoke = function() end; print("set, then in", pcall(function() r.Parent = workspace end), r.Parent)
print("in, then set", pcall(function() r.OnClientInvoke = function() end end)); print("in, nil", pcall(function() (r :: any).OnClientInvoke = nil end)); print("in, 5", pcall(function() (r :: any).OnClientInvoke = 5 end))
r.Parent = game:GetService("ReplicatedStorage"); print("in storage", pcall(function() r.OnClientInvoke = function() end end))
r.Parent = game:GetService("ServerStorage"); print("in server storage", pcall(function() r.OnClientInvoke = function() end end))
