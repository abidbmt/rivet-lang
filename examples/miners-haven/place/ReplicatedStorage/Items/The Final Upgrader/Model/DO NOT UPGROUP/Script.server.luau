
--[[
local R, G, B = math.random(155,255)/255, math.random(155,255)/255, math.random(155,255)/255
local R2, G2, B2 = math.random(0,255)/255, math.random(0,255)/255, math.random(0,255)/255
local Rto2, Bto2, Gto2 = R-R2, G-G2, B-B2

coroutine.resume(coroutine.create(function()
    while true do
        for i = 0, 40 do
            wait()
            local R3, G3, B3 = R-Rto2*(i/40), G-Gto2*(i/40), B-Bto2*(i/40)
            if R-Rto2*(i/40) > 1 then R3 = 1 elseif R-Rto2*(i/40) < 0 then R3 = 0 end
            if G-Gto2*(i/40) > 1 then G3 = 1 elseif G-Gto2*(i/40) < 0 then G3 = 0 end
            if B-Bto2*(i/40) > 1 then B3 = 1 elseif B-Bto2*(i/40) < 0 then B3 = 0 end
            for p,x in pairs(script.Parent:GetChildren()) do
                if x.Name == 'ColorPart' then
                    for k,v in pairs(x:GetChildren()) do
                        if v:IsA('SurfaceGui') then
                            v.Frame.BackgroundColor3 = Color3.new(R3, B3, G3)
                        end
                    end
                end
            end
        end
        local R3, G3, B3 = R-Rto2, G-Gto2, B-Bto2
        if R-Rto2 > 1 then R3 = 1 elseif R-Rto2 < 0 then R3 = 0 end
        if G-Gto2 > 1 then G3 = 1 elseif G-Gto2 < 0 then G3 = 0 end
        if B-Bto2 > 1 then B3 = 1 elseif B-Bto2 < 0 then B3 = 0 end
        R = R3 G = G3 B = B3
        R2 = math.random(0,255)/255
        G2 = math.random(0,255)/255
        B2 = math.random(0,255)/255
        Rto2 = R-R2 Gto2 = G-G2 Bto2 = B-B2 
    end
end))
]]
while true do
	for i=1,255 do
		wait()
		for e,Child in pairs(script.Parent:GetChildren()) do
			for k,v in pairs(Child:GetChildren()) do
				if v:IsA('SurfaceGui') then
					v.Frame.BackgroundColor3 = Color3.fromHSV(i/255,0.5,0.5)
				end
			end			
		end
	end
end