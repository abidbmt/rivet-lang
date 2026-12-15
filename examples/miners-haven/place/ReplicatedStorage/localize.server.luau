local function normify(str)
	str = string.lower(string.gsub(string.gsub(str," ","_"),"[^a-zA-Z0-9 - _]",""))
	if #str > 30 then
		str = string.sub(str,1,30)
	end
	return str
end


local ItemTable = game.LocalizationService.ItemTable2

local Entries = {}

for i,Item in pairs(game.ReplicatedStorage.Items:GetChildren()) do
	local Entry = {}
	Entry.Key = "itemname_"..normify(Item.Name)
	Entry.Source = Item.Name
	Entry.Values = {}
	table.insert(Entries,Entry)
end

ItemTable:SetEntries(Entries)
