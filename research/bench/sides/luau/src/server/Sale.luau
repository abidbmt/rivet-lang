--!strict
local Sale = {}

Sale.factor = 1

function Sale.start(factor: number)
	Sale.factor = factor
end

return Sale
