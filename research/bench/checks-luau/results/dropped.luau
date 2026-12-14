--!strict
local function buy(coins: number, price: number): (number?, string?)
	if price > coins then
		return nil, "need more coins"
	end
	return coins - price, nil
end

buy(5, 9)
return buy
