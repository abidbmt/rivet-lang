
local MoneyLib = require(game.ReplicatedStorage.MoneyLib)

local First
while true do
	local Today = math.floor(os.time()/(60*60*24))
	local OrderedDataStore = game:GetService("DataStoreService"):GetOrderedDataStore("LifeSkipped"..tostring(Today))
	script.Parent.List:ClearAllChildren()
	local Pages = OrderedDataStore:GetSortedAsync(false, 10)
	local Data = Pages:GetCurrentPage()
	First = false
	local Count = 0
	for k,v in pairs(Data) do
		Count = Count + 1
		spawn(function()
			local Amount = v.value
			
			local Num = tonumber(Amount)
			if Num and Num > 999 then
				Amount = MoneyLib.DealWithPoints(Num)
			end			
			
			if First then
				local Position = k
				local PlayerId = v.key
				
				local PlayerName = game.Players:GetNameFromUserIdAsync(PlayerId)
				local Scorecard = script.Parent.Sample:Clone()
				Scorecard.Name = PlayerName
				Scorecard.Amount.Text = Amount
				Scorecard.PlayerName.Text = PlayerName
				Scorecard.Position = UDim2.new(0,0,0,50*(k-1))
				Scorecard.Place.Text = "#"..k
				Scorecard.LayoutOrder = k
				Scorecard.Parent = script.Parent.List
				Scorecard.Visible = true
			else
				First = true
				local Position = k
				local PlayerId = v.key
				
				local PlayerName = game.Players:GetNameFromUserIdAsync(PlayerId)
				script.Parent.Winner.WinnerName.Text = PlayerName
				script.Parent.Winner.Amount.Text = Amount
				script.Parent.Winner.Thumbnail.Image = "https://www.roblox.com/bust-thumbnail/image?width=420&height=420&format=png&userId="..PlayerId				
			end
		end)
	end
	script.Parent.Winner.Visible = Count > 0
	wait(300)
end