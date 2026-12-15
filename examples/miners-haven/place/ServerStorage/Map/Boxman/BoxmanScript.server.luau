local strings = {"go away","chill","get outta here","bounce","go on, git","you're gonna get us popped","come back tomorrow","leave me alone",
	"don't be greedy","ya like jazz? no? go away then","can you dont","go home","box machine broke","no u","understandable have a good day",
	"be gone","stop clicking me","yes can i get uhhh large fries","i've got all day","Error 404 box not found","can you can't",
	"you have been stopped"}

local DataStore = game:GetService("DataStoreService"):GetDataStore("GlobalAnnouncement")


local Rand = Random.new(os.time())

game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Player:FindFirstChild("Boxman") ~= nil then
			local Today = math.floor(os.time()/(60*60*24))
			if Player.Boxman.Value < Today then
				
				local Streak = Player.LoginStreak.Value or 0
				
				local Box = "Regular"
				local Amount = 1				
				
				Player.Boxman.Value = Today
				local Chance = Rand:NextInteger(1,100000)
				
				if Chance == 77777 or (Streak >= 90 and Chance == 66666) then
					Box = "Magnificent"
					Amount = 1
					local Data = {Player.Name.." got a Magnificent Box from the stranger!",{0.15,1,0.9},{0,0,0},{0.3,0.9,1}}
					game.ServerStorage.ReportEvent:Invoke(Player, "boxmanmag",1)
					pcall(function()
						DataStore:SetAsync("Announcement",Data)
					end)						
				elseif Chance <= 15000 then
					Box = "Regular"
					Amount = 1
				elseif Chance <= 20000 then
					Box = "Regular"
					Amount = 2
				elseif Chance <= 25000 then
					Box = "Regular"
					Amount = 3
					if Streak >= 10 and Rand:NextInteger(1,3) == 2 then
						Amount = 5
					end						
				elseif Chance <= 50000 then
					Box = "Unreal"
					Amount = 1
				elseif Chance <= 55000 then
					Box = "Unreal"
					Amount = 2
					if Streak >= 20 and Rand:NextInteger(1,3) == 2 then
						Amount = 4
					end					
				elseif Chance <= 65000 then
					Box = "Red-Banded"
					Amount = 1
				elseif Chance <= 85000 then
					Box = "Inferno"
					Amount = 1
				elseif Chance <= 86000 then
					Box = "Inferno"
					Amount = 2
					if Streak >= 30 and Rand:NextInteger(1,3) == 2 then
						Amount = 3
					end
				elseif Chance <= 90000 then
					Box = "Spectral"
					Amount = 1
					if Streak >= 60 and Rand:NextInteger(1,3) == 2 then
						Amount = 2
					end					
				elseif Chance <= 95000 then
					Box = "Luxury"
					Amount = 1
				else
					Box = "Luxury"
					Amount = 2
				end

				local Real = Player.Crates:FindFirstChild(Box)
				Real.Value = Real.Value + Amount				
				
				
				local Prefix = (Amount == 1 and "") or (Amount.." ") 				
				local CurString = "+"..Amount.." "..Box.." Box"
				
				local Box = game.ReplicatedStorage.Boxes:FindFirstChild(Box)
				
				game.ReplicatedStorage.Currency:FireClient(Player,Target,CurString,Box.BoxColor.Value,3,131144461)	
				game.ReplicatedStorage.CurrencyPopup:FireClient(Player,Prefix..Box.Name.." Box",Box.BoxColor.Value,"rbxassetid://"..Box.ThumbnailId.Value)					
				
			else
				local String = strings[math.random(1,#strings)]
				game.ReplicatedStorage.Currency:FireClient(Player,script.Parent.Hitbox,String,Color3.new(0.6,0.6,0.6),3)
			end
		end
	end
end)