-- By hand: research/bench/screens.luau's "by hand", keeping the game's items and coins as Rivet's
-- version keeps them. The shop job builds the rows and keeps nothing; the price job's shop keeps
-- each row's price label, and a change sets the item's price and that label's text.
local ITEMS = 50

local function item_list()
	local list = {}

	for i = 1, ITEMS do
		list[i] = { id = i, name = `Item {i}`, price = i }
	end

	return list
end

local items = {}
local coins = 0
local coins_text: TextLabel = nil :: any
local labels: { TextLabel } = {}

local function shop(holder: Instance): Frame
	items = item_list()
	local root = Instance.new("Frame")
	local title = Instance.new("TextLabel")
	title.Text = "Shop"
	title.Parent = root

	for _, item in items do
		local row = Instance.new("Frame")
		local name = Instance.new("TextLabel")
		name.Text = item.name
		name.Parent = row
		local price = Instance.new("TextLabel")
		price.Text = `{item.price} coins`
		price.Parent = row
		row.Parent = root
	end

	root.Parent = holder
	return root
end

local function price_shop(holder: Instance): Frame
	items = item_list()
	local root = Instance.new("Frame")
	local title = Instance.new("TextLabel")
	title.Text = "Shop"
	title.Parent = root

	for i, item in items do
		local row = Instance.new("Frame")
		local name = Instance.new("TextLabel")
		name.Text = item.name
		name.Parent = row
		local price = Instance.new("TextLabel")
		price.Text = `{item.price} coins`
		price.Parent = row
		labels[i] = price
		row.Parent = root
	end

	root.Parent = holder
	return root
end

local function coins_label(holder: Instance): TextLabel
	coins = 0
	local label = Instance.new("TextLabel")
	label.Text = `Coins: {coins}`
	label.Parent = holder
	coins_text = label
	return label
end

local function set_coins(n: number)
	coins = n
	coins_text.Text = `Coins: {n}`
end

local function set_price(i: number, price: number)
	items[i].price = price
	labels[i].Text = `{price} coins`
end

return {
	shop = shop,
	price_shop = price_shop,
	coins_label = coins_label,
	set_coins = set_coins,
	set_price = set_price,
}
