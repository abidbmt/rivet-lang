-- `User`, which names a person: what makes one, and what takes one where a number was taken before. As a text it is 26
-- letters, `U1.AQAAAAKC90pN...`, with more in it than their number: the stand-in says that it doesn't know them.
local Players = game:GetService("Players")
local function ask(name, f, ...)
	local got = table.pack(pcall(f, ...))
	local out = {}
	for i = if got[1] then 2 else 1, got.n do
		table.insert(out, (string.gsub(tostring(got[i]), "^%S+:%d+: ", "")))
	end
	print(`{name} = {table.concat(out, " | ")}`)
end
local five = User.fromId(5)
ask("made", function()
	return typeof(five), type(five), five.Id, typeof(five.Id)
end)
ask("the same", function()
	return five == User.fromId(5), five == User.fromId(6), rawequal(five, User.fromId(5))
end)
for name, v in { ["a user"] = five, ["a number"] = 5, ["a text"] = "5", ["a word"] = "x", ["true"] = true, ["a half"] = 5.5 } do
	ask(`GetPlayerByUserId of {name}`, function()
		return Players:GetPlayerByUserId(v :: any)
	end)
	ask(`fromId of {name}`, function()
		return User.fromId(v :: any).Id
	end)
end
ask("fromId of nothing", function()
	return (User :: any).fromId().Id
end)
ask("a member that isn't", function()
	return (five :: any).Name
end)
ask("set", function()
	(five :: any).Id = 6
end)
