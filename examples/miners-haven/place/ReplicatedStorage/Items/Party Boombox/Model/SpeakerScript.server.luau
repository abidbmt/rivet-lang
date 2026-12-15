wait(2)

local Model = script.Parent
local bb = Model.BoomBox
local bb2 = Model.BoomBox2

local Songs = {178655848,160442087,183596502,142897793}

spawn(function()
	local count = 0
	while script.Parent.Parent do
		wait(math.random(1,10)/40)
		bb.Mesh.Scale = Vector3.new(1,0.9,1)
		bb2.Mesh.Scale = Vector3.new(1,0.9,1)
		wait(math.random(1,10)/40)
		count = count + 1
		if count >= 5 then
			local bc = BrickColor.Random()
			Model.Disco.BrickColor = bc
			Model.Disco.PointLight.Color = bc.Color
			count = 0
		end
		bb.Mesh.Scale = Vector3.new(1,1.3,1)
		bb2.Mesh.Scale = Vector3.new(1,1.3,1)
	end
end)

wait(1)

Model.Disco.Music:Play()

while wait(1) do	
	if Model.Disco.Music.TimePosition == 0 and Model.Disco.Music.IsPlaying == false and Model.Disco.Music.IsPaused == true then
		Model.Disco.Music.SoundId = "http://roblox.com/asset?id="..Songs[math.random(1,#Songs)]
		Model.Disco.Music:Play()
	elseif Model.Disco.Music.TimePosition >= Model.Disco.Music.TimeLength - 0.1 then
		Model.Disco.Music:Stop()
	end
end
