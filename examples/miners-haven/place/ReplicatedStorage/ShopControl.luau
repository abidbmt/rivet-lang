wait(1)
Tables = {}

Tables.Droppers = {}
Tables.Furnaces = {}
Tables.Upgraders = {}
Tables.Decorations = {}
Tables.Research = {}
Tables.Crystals = {}



Tables.SortedDroppers = {}
Tables.SortedFurnaces = {}
Tables.SortedUpgraders = {}
Tables.SortedDecorations = {}
Tables.SortedResearch = {}
Tables.SortedCrystals = {}


Tables.RawTypes = {"Droppers","Furnaces","Upgraders","Decorations","Research","Miscs","Crystals"}
Tables.Sets = {"Droppers","Furnaces","Upgraders","Decorations","Crystals","Upgrades"}

Items = {}

Tables.ShortenMoneyString = require(game.ReplicatedStorage.MoneyLib).HandleMoney

Tables.Sort = function(Table)
	local NewTable = {}
	for i,v in pairs(Table) do
		if v:FindFirstChild("Crystals") then
			v.Cost.Value = v.Crystals.Value
		end
		--[[
		if v:FindFirstChild("New") then
			table.insert(NewTable,v)
			table.remove(Table,i)			
		end
		]]
	end
	
	for e=1,#Table do
		local LowestPrice = Table[1]
		local LowestPos = 1
		for i,v in pairs(Table) do
			if (v.Cost.Value < LowestPrice.Cost.Value) then
				LowestPrice = v
				LowestPos = i
			end
		end
		table.remove(Table,LowestPos)
		table.insert(NewTable,LowestPrice)
	end
	return NewTable
end


for i,v in pairs(game.ReplicatedStorage.Items:GetChildren()) do
	table.insert(Items,v.ItemId.Value,v)
	if v:FindFirstChild("ItemType") and v.ItemType.Value ~= 6 and v.ItemType.Value ~= 5 and Tables.RawTypes[v.ItemType.Value] ~= nil then
		local success,error = pcall(function() table.insert( Tables[ Tables.RawTypes[ v.ItemType.Value ] ] ,v) end)
		if not success then
			print(v.Name)
			print(v.ItemType.Value)
			print(error)
		end
	end
end

for i,v in pairs(Tables.Sets) do
	if v ~= "Upgrades" then
		Tables["Sorted"..v] = Tables.Sort(Tables[v])
	end
end

return Tables