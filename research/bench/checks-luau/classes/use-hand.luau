--!strict
local Gun = {}
Gun.__index = Gun
type Gun = typeof(setmetatable({} :: { ammo: number }, Gun))

function Gun.new(ammo: number): Gun
	return setmetatable({ ammo = ammo }, Gun)
end

function Gun.fire(self: Gun): number
	self.ammo -= 1
	return self.ammo
end

local gun = Gun.new(10)
gun.fire()
gun.ammmo = 5
return gun
