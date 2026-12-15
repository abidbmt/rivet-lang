--!form shop, coins_label, set_coins, set_price
-- The three jobs of research/screens.md, timed for one form: `rivet_form` holds its functions and
-- `rivet_form_name` its name. One change of coins reaching its label; one item's price changing in
-- the game's list and reaching its row; a shop of 50 rows built and taken down, last, since the
-- stand-in never frees a destroyed Instance and the heap it leaves would slow what came after. A
-- change counts once the deferred work it queued has run: on Roblox the harness defers itself once
-- after each change, and Roblox stops a chain of more than 80 defers in a frame, so it waits a
-- frame before each timed batch of at most 50, untimed. Off Roblox the stand-in runs what was
-- deferred.
local form, name = rivet_form, rivet_form_name
local standin = __standin == true
local ITEMS = 50
local SHOPS = if standin then 40 else 10
local CHANGES = if standin then 10000 else 500
local BATCH = if standin then CHANGES else 50

local step = if standin
	then __flush
	else function()
		task.defer(coroutine.running())
		coroutine.yield()
	end

-- A frame passes, untimed, so no chain of defers runs past Roblox's limit.
local function breathe()
	if not standin then
		task.wait()
	end
end

breathe()
local holder = Instance.new("ScreenGui")
holder.Parent = game:GetService("StarterGui")

local function texts(root: Instance): { [string]: number }
	local seen = {}

	for _, d in root:GetDescendants() do
		if d:IsA("TextLabel") then
			seen[d.Text] = (seen[d.Text] or 0) + 1
		end
	end

	return seen
end

local function us(seconds: number, n: number): string
	return string.format("%.3f", seconds / n * 1e6)
end

-- Changes, timed in batches: `change(i)` for i = 1, CHANGES.
local function changes(change: (number) -> ()): number
	local took, i = 0, 0

	while i < CHANGES do
		breathe()
		local started = os.clock()

		for _ = 1, BATCH do
			i += 1
			change(i)
			step()
		end

		took += os.clock() - started
	end

	return took
end

-- One change of coins reaching its label.
do
	local label = form.coins_label(holder)
	step()
	local took = changes(form.set_coins)
	print(`{us(took, CHANGES)} us a label, {name}: {label.Text}`)
	label:Destroy()
	step()
end

-- One item's price changing in a mounted shop of 50.
do
	local root = (form.price_shop or form.shop)(holder)
	step()
	local set_price = form.set_price

	local took = changes(function(i)
		set_price(i % ITEMS + 1, 1000 + i)
	end)

	local seen, labels, sum = texts(root), 0, 0

	for text, n in seen do
		local price = string.match(text, "^(%d+) coins$")

		if price then
			labels += n
			sum += tonumber(price) * n
		end
	end

	print(`{us(took, CHANGES)} us a price, {name}: price labels {labels}, their sum {sum}`)
	root:Destroy()
	step()
end

-- A shop of 50 rows, built and taken down.
do
	local root = form.shop(holder)
	step()
	local seen = texts(root)
	local rows = #root:GetChildren() - 1
	root:Destroy()
	step()
	local left = #holder:GetDescendants()
	local shop = form.shop
	local took = 0

	for _ = 1, SHOPS, 10 do
		breathe()
		local started = os.clock()

		for _ = 1, 10 do
			local made = shop(holder)
			step()
			made:Destroy()
			step()
		end

		took += os.clock() - started
	end

	local held = `rows {rows}, Item 25 {seen["Item 25"]}, 50 coins {seen["50 coins"]}, left {left}`
	print(`{us(took, SHOPS)} us a shop, {name}: {held}`)
end
