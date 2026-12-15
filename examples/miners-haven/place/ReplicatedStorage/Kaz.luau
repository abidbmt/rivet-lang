local CamLib = {}


CamLib.SoftStartEnd = function(x)
	--Courtsey of ScriptOn
    if (x < 0.5) then
        return 2*x*x
    else
        return -1+(4-2*x)*x
    end
end

CamLib.OutBack = function(x) 
	local invRatio = x - 1 
	return CamLib.SoftStartEnd(math.pow(invRatio, 2) * (2.7 * invRatio + 1.7) + 1 )
end


local Tweening = false
local LastTween = 0


function CamLib.Tween(StartCFrame, EndCFrame, EndFocus, Time, Func, Override, EndFoV, TweenFocus)
	
	Func = Func or "SoftStartEnd"
	TweenFocus = TweenFocus or false
	

	
	local StartFocus = StartCFrame + (StartCFrame.lookVector * 100)
	
	local StartFoV = workspace.CurrentCamera.FieldOfView
	EndFoV = EndFoV or workspace.CurrentCamera.FieldOfView
	local FoVDifference = EndFoV - StartFoV
	
	Override = Override or false	
	
	if Tweening then
		if Override then
			game:GetService("RunService"):UnbindFromRenderStep("KazTween")
		else
			return false
		end
	end
	
	coroutine.resume(coroutine.create(function() 	
	
		local StartTime = tick()
		local EndTime = tick() + Time	
		
		Tweening = true
		LastTween = StartTime
		
		local LastTick = 0
	
		game:GetService("RunService"):BindToRenderStep("KazTween",1,function()
			local Progress = CamLib[Func]((tick() - StartTime) / (EndTime - StartTime))
			local Target
		
			if Progress <= 1 then
				Target = StartCFrame:lerp(EndCFrame,Progress)

				workspace.CurrentCamera.FieldOfView = StartFoV + (FoVDifference * Progress)
			else
				Target = EndCFrame
				workspace.CurrentCamera.FieldOfView = EndFoV
			end
			
			local FocusTarget
			
			if not TweenFocus then
				FocusTarget = EndFocus.p
			else
				FocusTarget = StartFocus.p:lerp(EndFocus.p,Progress)
			end
			
			workspace.CurrentCamera.CFrame = CFrame.new(Target.p, FocusTarget)
		end)
		
		wait(Time)
		
		if LastTween == StartTime then
			game:GetService("RunService"):UnbindFromRenderStep("KazTween")
			Tweening = false
		end
		
	end))	
end 

return CamLib
