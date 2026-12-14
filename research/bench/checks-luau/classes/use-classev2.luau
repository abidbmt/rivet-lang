--!strict
-- The library is copied beside this file by classes.sh, its `require(script.Types)` as `require("./Types")`.
local Classe = require("./Classe")
local Gun = Classe.meta({})
type Self = Classe.Self<typeof(Gun)>

function Gun.construct(self)
	self.ammo = 10
	return self
end

function Gun.fire(self: Self): number
	self.ammo -= 1
	return self.ammo
end

local Built = Classe.build(Gun)
local gun = Built.new()
gun.fire()
gun.ammmo = 5
return gun
