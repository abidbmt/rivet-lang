-- Pain 40: every library in the collection that writes a screen or keeps it in step with the
-- game, on the same three jobs, beside the same jobs done by hand.
--   shop: a frame with a title and 50 rows (a frame, the item's name, its price), built from the
--         game's list of items, then taken down.
--   coins: a mounted label shows "Coins: n"; one job is one change of n reaching the label.
--   price: the mounted shop; one job is one item's price changing in the game's list and
--          reaching its row.
-- Each library writes these the way its documentation shows. Libraries that hold state only (no
-- Instances) do the coins job, with the label set by the library's own subscription or effect.
-- Builders make a screen once and do the shop job only. Immediate-mode libraries (Iris, Plasma,
-- EgooE, jello, miu, ink) run the whole screen every frame: there one change is one frame.
-- Built and run by research/bench/screens.sh.

local TS = require(Packages.rbxts_include.RuntimeLib)
-- ONLY names the libraries to run, by commas; a bundle for Roblox, which takes no arguments,
-- bakes it in as __only, with only the modules those libraries load. MODE "trace" prints why a
-- check failed; "checks" stops after the checks.
local ONLY, MODE = ...
ONLY = if ONLY == "" then nil else ONLY or __only
local TRACE, CHECKS = MODE == "trace", MODE == "checks"
local function chosen(name)
	return not ONLY or table.find(string.split(ONLY, ","), name) ~= nil
end

local ITEMS = 50
local function itemList()
	local list = {}
	for i = 1, ITEMS do list[i] = { id = i, name = `Item {i}`, price = i } end
	return list
end
local function withPrice(list, i, price)
	local new = table.clone(list)
	new[i] = { id = list[i].id, name = list[i].name, price = price }
	return new
end

-- Each library: shop(holder) -> destroy; coins(holder) -> set(n); price(holder) -> set(i, p).
local libraries = {}
-- A library that does not load is named, with why, and left out.
local function define(name, make)
	if not chosen(name) then return end
	local loaded, lib = xpcall(make, function(e) return tostring(e) .. (if TRACE then "\n" .. debug.traceback() else "") end)
	if loaded then libraries[name] = lib else print(`check | {name} | load: {if TRACE then lib else string.gsub(lib, "\n.*", "")}`) end
end

libraries["by hand"] = {
	shop = function(holder)
		local root = Instance.new("Frame")
		local title = Instance.new("TextLabel")
		title.Text = "Shop"
		title.Parent = root
		for _, item in itemList() do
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
		return function() root:Destroy() end
	end,
	coins = function(holder)
		local label = Instance.new("TextLabel")
		label.Text = "Coins: 0"
		label.Parent = holder
		return function(n) label.Text = `Coins: {n}` end, function() label:Destroy() end
	end,
	price = function(holder)
		local root = Instance.new("Frame")
		local labels = {}
		for i, item in itemList() do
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
		return function(i, p) labels[i].Text = `{p} coins` end, function() root:Destroy() end
	end,
}

define("react-lua", function()
	local React = require(Packages.jsdotlua["@jsdotlua"].react)
	local ReactRoblox = require(Packages.jsdotlua["@jsdotlua"]["react-roblox"])
	local e = React.createElement
	local Row = React.memo(function(props)
		return e("Frame", {}, {
			Name = e("TextLabel", { Text = props.item.name }),
			Price = e("TextLabel", { Text = `{props.item.price} coins` }),
		})
	end)
	local function Shop(props)
		local children = { Title = e("TextLabel", { Text = "Shop" }) }
		for _, item in props.items do children[`Item{item.id}`] = e(Row, { item = item }) end
		return e("Frame", {}, children)
	end
	return {
		shop = function(holder)
			local root = ReactRoblox.createLegacyRoot(holder)
			root:render(e(Shop, { items = itemList() }))
			return function() root:unmount() end
		end,
		coins = function(holder)
			local set
			local function Coins()
				local coins, setCoins = React.useState(0)
				set = setCoins
				return e("TextLabel", { Text = `Coins: {coins}` })
			end
			local root = ReactRoblox.createLegacyRoot(holder)
			root:render(e(Coins))
			return function(n) set(n) end, function() root:unmount() end
		end,
		price = function(holder)
			local set, list
			local function App()
				local items, setItems = React.useState(itemList)
				set, list = setItems, items
				return e(Shop, { items = items })
			end
			local root = ReactRoblox.createLegacyRoot(holder)
			root:render(e(App))
			return function(i, p) set(withPrice(list, i, p)) end, function() root:unmount() end
		end,
	}
end)

-- Fusion 0.3 sets a Value with value:set(x); hotfusion, its fork, returns a setter beside the Value.
local function fusion3(Fusion, setterForm)
	local Children = Fusion.Children
	local function value(scope, x)
		local v, set = scope:Value(x)
		return v, if setterForm then set else function(y) v:set(y) end
	end
	local function shop(scope, items, holder)
		return scope:New "Frame" {
			Parent = holder,
			[Children] = {
				scope:New "TextLabel" { Text = "Shop" },
				scope:ForValues(items, function(use, scope, item)
					return scope:New "Frame" {
						[Children] = {
							scope:New "TextLabel" { Text = item.name },
							scope:New "TextLabel" { Text = `{item.price} coins` },
						},
					}
				end),
			},
		}
	end
	return {
		shop = function(holder)
			local scope = Fusion.scoped(Fusion)
			shop(scope, (value(scope, itemList())), holder)
			return function() Fusion.doCleanup(scope) end
		end,
		coins = function(holder)
			local scope = Fusion.scoped(Fusion)
			local coins, set = value(scope, 0)
			scope:New "TextLabel" {
				Parent = holder,
				Text = scope:Computed(function(use) return `Coins: {use(coins)}` end),
			}
			return set, function() Fusion.doCleanup(scope) end
		end,
		price = function(holder)
			local scope = Fusion.scoped(Fusion)
			local items, set = value(scope, itemList())
			shop(scope, items, holder)
			return function(i, p) set(withPrice(Fusion.peek(items), i, p)) end, function() Fusion.doCleanup(scope) end
		end,
	}
end
define("Fusion 0.3", function() return fusion3(require(Packages.Fusion)) end)
define("hotfusion (@rbxts)", function()
	-- hotfusion takes Roblox's scheduler when `script` is an Instance or _G.UTIL_TARGET says
	-- "roblox" (its init.luau); in the bundle `script` is a table, so the bench says it.
	_G.UTIL_TARGET = "roblox"
	return fusion3(TS.import(Packages, Packages.node_modules["@rbxts"].hotfusion.out), true)
end)

define("Fusion 0.2 (Dionysusnu)", function()
	local Fusion = require(Packages.Fusion02)
	local New, Children, Value, Computed, ForValues = Fusion.New, Fusion.Children, Fusion.Value, Fusion.Computed, Fusion.ForValues
	local function shop(items, holder)
		return New "Frame" {
			Parent = holder,
			[Children] = {
				New "TextLabel" { Text = "Shop" },
				ForValues(items, function(item)
					return New "Frame" {
						[Children] = {
							New "TextLabel" { Text = item.name },
							New "TextLabel" { Text = `{item.price} coins` },
						},
					}
				end, Fusion.cleanup),
			},
		}
	end
	return {
		shop = function(holder)
			local root = shop(Value(itemList()), holder)
			return function() root:Destroy() end
		end,
		coins = function(holder)
			local coins = Value(0)
			local label = New "TextLabel" {
				Parent = holder,
				Text = Computed(function() return `Coins: {coins:get()}` end),
			}
			return function(n) coins:set(n) end, function() label:Destroy() end
		end,
		price = function(holder)
			local items = Value(itemList())
			local root = shop(items, holder)
			return function(i, p) items:set(withPrice(items:get(false), i, p)) end, function() root:Destroy() end
		end,
	}
end)

-- Ending a Vide root ends its effects but leaves the Instances it made; the game destroys them.
local function vide(vide)
	local create, source, indexes = vide.create, vide.source, vide.indexes
	local function mount(f, holder)
		local made
		local destroy = vide.mount(function() made = f(); return made end, holder)
		return function() destroy(); made:Destroy() end
	end
	local function shop(items)
		return create "Frame" {
			create "TextLabel" { Text = "Shop" },
			indexes(items, function(item)
				return create "Frame" {
					create "TextLabel" { Text = function() return item().name end },
					create "TextLabel" { Text = function() return `{item().price} coins` end },
				}
			end),
		}
	end
	return {
		shop = function(holder)
			local items = source(itemList())
			return mount(function() return shop(items) end, holder)
		end,
		coins = function(holder)
			local coins = source(0)
			local destroy = mount(function()
				return create "TextLabel" { Text = function() return `Coins: {coins()}` end }
			end, holder)
			return function(n) coins(n) end, destroy
		end,
		price = function(holder)
			local items = source(itemList())
			local destroy = mount(function() return shop(items) end, holder)
			return function(i, p) items(withPrice(items(), i, p)) end, destroy
		end,
	}
end
define("Vide", function() return vide(require(Packages.Vide)) end)
define("Vide (littensy)", function() return vide(require(Packages.VideLittensy)) end)

define("Seam", function()
	local Seam = require(Packages.Seam)
	local New, Children, Value, Computed, ForPairs = Seam.New, Seam.Children, Seam.Value, Seam.Computed, Seam.ForPairs
	local function shop(items, holder)
		return New("Frame", {
			Parent = holder,
			[Children] = {
				New("TextLabel", { Text = "Shop" }),
				New("Frame", {
					[Children] = ForPairs(items, function(_, _, item)
						return New("Frame", {
							[Children] = {
								New("TextLabel", { Text = item.name }),
								New("TextLabel", { Text = `{item.price} coins` }),
							},
						})
					end),
				}),
			},
		})
	end
	return {
		shop = function(holder)
			local root = shop(Value(itemList()), holder)
			return function() root:Destroy() end
		end,
		coins = function(holder)
			local coins = Value(0)
			local label = New("TextLabel", {
				Parent = holder,
				Text = Computed(function(use) return `Coins: {use(coins)}` end),
			})
			return function(n) coins.Value = n end, function() label:Destroy() end
		end,
		price = function(holder)
			local items = Value(itemList())
			local root = shop(items, holder)
			return function(i, p) items.Value = withPrice(items.Value, i, p) end, function() root:Destroy() end
		end,
	}
end)

-- fluid lays out reactive children on its own frame step, which a client's PreRender drives; a
-- server has none, so the benchmark steps it after each change, as a frame would.
define("fluid", function()
	local fluid = require(Packages.fluid)
	local step = fluid.provide_scheduler()
	local create, source, for_values, root = fluid.create, fluid.source, fluid.for_values, fluid.root
	local function shop(items)
		return create "Frame" {
			create "TextLabel" { Text = "Shop" },
			for_values(items, function(item)
				return create "Frame" {
					create "TextLabel" { Text = item.name },
					create "TextLabel" { Text = `{item.price} coins` },
				}
			end),
		}
	end
	local function mount(holder, f)
		local made
		local destroy = root(function()
			made = f()
			made.Parent = holder
		end)
		step(1 / 60)
		return function() destroy(); made:Destroy() end
	end
	return {
		shop = function(holder)
			local items = source(itemList())
			return mount(holder, function() return shop(items) end)
		end,
		coins = function(holder)
			local coins = source(0)
			local destroy = mount(holder, function()
				return create "TextLabel" { Text = function() return `Coins: {coins()}` end }
			end)
			return function(n) coins(n); step(1 / 60) end, destroy
		end,
		price = function(holder)
			local items = source(itemList())
			local destroy = mount(holder, function() return shop(items) end)
			return function(i, p) items(withPrice(items(), i, p)); step(1 / 60) end, destroy
		end,
	}
end)

define("Min", function()
	local Min = require(Packages.Min)
	local Make, State = Min.Make, Min.State
	local function shop(prices, holder)
		local rows = { Make("TextLabel", { Text = "Shop" }) }
		for i, item in itemList() do
			table.insert(rows, Make("Frame", {
				Make("TextLabel", { Text = item.name }),
				Make("TextLabel", { Text = if prices then prices[i] else `{item.price} coins` }),
			}))
		end
		rows.Parent = holder
		return Make("Frame", rows)
	end
	return {
		shop = function(holder)
			local root = shop(nil, holder)
			return function() root:Destroy() end
		end,
		coins = function(holder)
			local coins = State(0)
			local text = Min.Derive(function() return `Coins: {coins.Value}` end)
			local label = Make("TextLabel", { Parent = holder, Text = text })
			-- Min's Derived:destroy walks its dependency list's array part as states and errors.
			return function(n) coins.Value = n end, function() label:Destroy() end
		end,
		price = function(holder)
			local prices = {}
			for i, item in itemList() do prices[i] = State(`{item.price} coins`) end
			local root = shop(prices, holder)
			return function(i, p) prices[i].Value = `{p} coins` end, function() root:Destroy() end
		end,
	}
end)

-- katalyst runs a function given as a property once (its README shows one as reactive), so a
-- changing text is a State of its own, set with the whole string.
define("katalyst", function()
	local Katalyst = require(Packages.Katalyst)
	local New, State = Katalyst.New, Katalyst.State
	local function shop(prices, holder)
		local rows = { New "TextLabel" { Text = "Shop" } }
		for i, item in itemList() do
			table.insert(rows, New "Frame" {
				Children = {
					New "TextLabel" { Text = item.name },
					New "TextLabel" { Text = prices and prices[i] or `{item.price} coins` },
				},
			})
		end
		return New "Frame" { Parent = holder, Children = rows }
	end
	return {
		shop = function(holder)
			shop(nil, holder)
			return function() holder:ClearAllChildren() end
		end,
		coins = function(holder)
			local text = State("Coins: 0")
			New "TextLabel" { Parent = holder, Text = text }
			return function(n) text:set(`Coins: {n}`) end, function() holder:ClearAllChildren() end
		end,
		price = function(holder)
			local prices = {}
			for i, item in itemList() do prices[i] = State(`{item.price} coins`) end
			shop(prices, holder)
			return function(i, p) prices[i]:set(`{p} coins`) end, function() holder:ClearAllChildren() end
		end,
	}
end)

define("Stream", function()
	local Stream = require(Packages.Stream)
	local n = 0
	return {
		coins = function(holder)
			n += 1
			local scope = Stream.Scope("Bench", `Coins{n}`)
			local coins = scope:Value(0)
			local text = scope:Computed(function() return `Coins: {coins:get()}` end)
			local label = Instance.new("TextLabel")
			label.Parent = holder
			scope:Bind(label) { Text = text }
			return function(v) coins:set(v) end, function() scope:Destroy(); label:Destroy() end
		end,
	}
end)

define("Iris", function()
	local Iris = require(Packages.Iris)
	local view
	local holderNow
	local irisRoot = Instance.new("ScreenGui")
	irisRoot.Parent = game:GetService("StarterGui")
	Iris.Init(irisRoot, false)
	Iris:Connect(function() if view then view() end end)
	local function frame() Iris.Internal._cycle(1 / 60) end
	local function shop(items)
		return function()
			Iris.Window({ "Shop" })
			for _, item in items() do
				Iris.PushId(tostring(item.id))
				Iris.SameLine()
				Iris.Text({ item.name })
				Iris.Text({ `{item.price} coins` })
				Iris.End()
				Iris.PopId()
			end
			Iris.End()
		end
	end
	return {
		immediate = true,
		-- Iris keeps its own root; the check looks for its labels there.
		root = function() return irisRoot end,
		shop = function(holder)
			local list = itemList()
			view = shop(function() return list end)
			frame()
			return function() view = nil; frame() end
		end,
		coins = function(holder)
			local coins = 0
			view = function()
				Iris.Window({ "Coins" })
				Iris.Text({ `Coins: {coins}` })
				Iris.End()
			end
			frame()
			return function(n) coins = n; frame() end, function() view = nil; frame() end
		end,
		price = function(holder)
			local list = itemList()
			view = shop(function() return list end)
			frame()
			return function(i, p) if i then list = withPrice(list, i, p) end; frame() end, function() view = nil; frame() end
		end,
	}
end)

-- EgooE (iris-plasma) has Plasma's API, so the same driver writes both.
local function plasma(Plasma)
	local function shop(items)
		return function()
			Plasma.window("Shop", function()
				for _, item in items() do
					Plasma.useKey(item.id)
					Plasma.row(function()
						Plasma.label(item.name)
						Plasma.label(`{item.price} coins`)
					end)
				end
			end)
		end
	end
	return {
		immediate = true,
		shop = function(holder)
			local root = Plasma.new(holder)
			local list = itemList()
			local view = shop(function() return list end)
			Plasma.start(root, view)
			return function() Plasma.start(root, function() end) end
		end,
		coins = function(holder)
			local root = Plasma.new(holder)
			local coins = 0
			local function view() Plasma.label(`Coins: {coins}`) end
			Plasma.start(root, view)
			return function(n) coins = n; Plasma.start(root, view) end, function() Plasma.start(root, function() end) end
		end,
		price = function(holder)
			local root = Plasma.new(holder)
			local list = itemList()
			local view = shop(function() return list end)
			Plasma.start(root, view)
			return function(i, p) if i then list = withPrice(list, i, p) end; Plasma.start(root, view) end, function() Plasma.start(root, function() end) end
		end,
	}
end
define("Plasma", function() return plasma(require(Packages.Plasma)) end)
define("EgooE (iris-plasma)", function() return plasma(require(Packages.EgooE)) end)

-- State only: the coins job, the label set from the library's own subscription.
local function stateOnly(make)
	return {
		coins = function(holder)
			local label = Instance.new("TextLabel")
			label.Parent = holder
			local set, stop = make(function(text) label.Text = text end)
			return set, function() if stop then stop() end; label:Destroy() end
		end,
	}
end

define("Charm", function()
	local Charm = require(Packages.Charm)
	return stateOnly(function(show)
		local coins = Charm.atom(0)
		local text = Charm.computed(function() return `Coins: {coins()}` end)
		local stop = Charm.effect(function() show(text()) end)
		return function(n) coins(n) end, stop
	end)
end)
define("Reflex", function()
	local Reflex = require(Packages.Reflex)
	return stateOnly(function(show)
		local producer = Reflex.createProducer({ coins = 0 }, {
			setCoins = function(state, n) return { coins = n } end,
		})
		show("Coins: 0")
		local stop = producer:subscribe(function(state) return state.coins end, function(coins) show(`Coins: {coins}`) end)
		return function(n) producer.setCoins(n); producer:flush() end, function() stop(); producer:destroy() end
	end)
end)
define("signals (Roblox)", function()
	local signals = require(Packages.Signals)
	return stateOnly(function(show)
		local getCoins, setCoins = signals.createSignal(0)
		local getText = signals.createComputed(function(scope) return `Coins: {getCoins(scope)}` end)
		local stop = signals.createEffect(function(scope) show(getText(scope)) end)
		return function(n) setCoins(n) end, stop
	end)
end)
define("luau-signals", function()
	local s = require(Packages.LuauSignals)
	return stateOnly(function(show)
		local coins = s.signal(0)
		local text = s.computed(function() return `Coins: {coins()}` end)
		local stop = s.effect(function() show(text()) end)
		return function(n) coins(n) end, stop
	end)
end)
-- Vinum's head requires Internal.GetState in six modules, and the file is getState.luau, so it
-- does not load (on Roblox too, where the Instance takes the file's name).
define("Vinum", function()
	local Vinum = require(Packages.Vinum)
	return stateOnly(function(show)
		local scope = Vinum.Scoped()
		local coins = scope:Source(0)
		local text = scope:Derived(function(node) return `Coins: {Vinum.Use(node, coins)}` end)
		show(Vinum.Read(text))
		local stop = Vinum.Track(text, function() show(Vinum.Read(text)) end)
		return function(n) Vinum.Write(coins, n) end, function() stop(); Vinum.Kill(scope) end
	end)
end)
define("ReactiveTable", function()
	local ReactiveTable = require(Packages.ReactiveTable)
	return stateOnly(function(show)
		local state = ReactiveTable.new({ coins = 0 })
		show("Coins: 0")
		local connection = state:BindToKeyChanged("coins", function(n) show(`Coins: {n}`) end)
		return function(n) state.coins = n end, function() if typeof(connection) == "table" and connection.Disconnect then connection:Disconnect() end end
	end)
end)
define("Val", function()
	local Val = require(Packages.Val)
	return stateOnly(function(show)
		local coins = Val.new(0)
		local text = Val.calc(function(get) return `Coins: {get(coins)}` end)
		local stop = text:on(function(t) show(t) end, true)
		return function(n) coins:set(n) end, stop
	end)
end)

local function rbxts(name, ...)
	local m = Packages.node_modules["@rbxts"][name]
	for _, part in { ... } do m = m[part] end
	return TS.import(Packages, m)
end
define("modded-charm (@rbxts)", function()
	local Charm = rbxts("modded-charm", "out")
	return stateOnly(function(show)
		local coins = Charm.atom(0)
		local text = Charm.computed(function() return `Coins: {coins()}` end)
		local stop = Charm.effect(function() show(text()) end)
		return function(n) coins(n) end, stop
	end)
end)
define("amulet (@rbxts)", function()
	local amulet = rbxts("amulet", "src")
	return stateOnly(function(show)
		local coins = amulet.atom(0)
		local text = amulet.computed(function() return `Coins: {coins()}` end)
		local stop = amulet.effect(function() show(text()) end)
		return function(n) coins(n) end, stop
	end)
end)
define("Rotai", function()
	local Rotai = require(Packages.Rotai)
	return stateOnly(function(show)
		local coins = Rotai.atom(0)
		local store = Rotai.store.createStore(coins)
		show("Coins: 0")
		local connection = store:sub(function(n) show(`Coins: {n}`) end)
		return function(n) store:set(n) end, function() connection:Disconnect() end
	end)
end)
define("RoPinia", function()
	local pinia = require(Packages.RoPinia)
	local n = 0
	return stateOnly(function(show)
		n += 1
		local store = pinia.store.defineStore(`coins{n}`, {
			state = function() return { coins = 0 } end,
			getters = {},
			actions = { setCoins = function(self, k) self.coins.value = k end },
		})
		show("Coins: 0")
		store.coins._changedSignal:Connect(function(_, k) show(`Coins: {k}`) end)
		return function(k) store.setCoins(k) end, nil
	end)
end)
define("BasicState", function()
	local State = require(Packages.BasicState)
	return stateOnly(function(show)
		local state = State.new({ coins = 0 })
		show("Coins: 0")
		state:GetChangedSignal("coins"):Connect(function(n) show(`Coins: {n}`) end)
		return function(n) state:Set("coins", n) end, function() state:Destroy() end
	end)
end)
define("Cascade (@rbxts)", function()
	local Cascade = rbxts("cascade", "out").Cascade
	return stateOnly(function(show)
		local store = Cascade.new({ coins = 0 }, function(t) return { text = `Coins: {t.coins}` } end, {
			setCoins = function(t, n) t.coins = n end,
		})
		show(store:getState().text)
		local connection = store:subscribe(function(state) show(state.text) end)
		return function(n) store:setCoins(n) end, function() connection:Disconnect() end
	end)
end)
define("Crate (@rbxts)", function()
	local Crate = rbxts("crate", "out").Crate
	return stateOnly(function(show)
		local crate = Crate.new({ coins = 0 })
		show("Coins: 0")
		local connection = crate:onUpdate(function(state) show(`Coins: {state.coins}`) end)
		return function(n) crate:update({ coins = n }) end, function() connection:Disconnect(); crate:cleanup() end
	end)
end)
define("Depot (@rbxts)", function()
	local Depot = rbxts("depot", "out").Depot
	return stateOnly(function(show)
		-- 1.8.1 reads InitialState and Mutator; its README says initialState and mutator
		local depot = Depot.new({
			InitialState = { coins = 0 },
			Mutator = { setCoins = function(state, n) return { coins = n } end },
		})
		show("Coins: 0")
		local stop = depot:listen(function(_, state) show(`Coins: {state.coins}`) end)
		return function(n) depot:dispatch("setCoins", n) end, stop
	end)
end)
define("Rokux (@rbxts)", function()
	local Rokux = rbxts("rokux", "out").default
	return stateOnly(function(show)
		local store = Rokux.Store.new(Rokux.CreateReducer({
			SetCoins = function(state, action) return { coins = action.coins } end,
		}), { coins = 0 })
		show("Coins: 0")
		local connection = store.Changed:Connect(function(_, state) show(`Coins: {state.coins}`) end)
		return function(n) store:Dispatch({ type = "SetCoins", coins = n }) end, function() connection:Disconnect() end
	end)
end)
define("rodux-remastered (@rbxts)", function()
	local Rodux = rbxts("rodux-remastered", "out")
	return stateOnly(function(show)
		local store = Rodux.createStore(function(state, action)
			if action.type == "SetCoins" then return { coins = action.coins } end
			return state
		end, { coins = 0 })
		show("Coins: 0")
		local stop = store.subscribe(function() show(`Coins: {store.getState().coins}`) end)
		return function(n) store.dispatch({ type = "SetCoins", coins = n }) end, stop
	end)
end)
define("Silo (@rbxts)", function()
	local createSilo = rbxts("silo", "out").createSilo
	return stateOnly(function(show)
		local silo = createSilo({ coins = 0 }, {
			setCoins = function(state, n) return { coins = n } end,
		})
		show("Coins: 0")
		local stop = silo.subscribe(function(state) show(`Coins: {state.coins}`) end)
		return function(n) silo.actions.setCoins(n) end, stop
	end)
end)
define("observer (@rbxts)", function()
	local observer = rbxts("observer", "out")
	return stateOnly(function(show)
		local coins = observer.MutableLiveData.new(0)
		local watch = observer.Observer.new()
		coins:observe(watch)
		show("Coins: 0")
		watch:connect(function(n) show(`Coins: {n}`) end)
		return function(n) coins:setValue(n) end, function() coins:removeAllObservers() end
	end)
end)
define("action-journal (@rbxts)", function()
	local StateManager = rbxts("action-journal", "out").StateManager
	return stateOnly(function(show)
		local state = StateManager.new({ coins = 0 })
		show("Coins: 0")
		local stop = state:whenPathChanged("coins", function() show(`Coins: {state:getPath("coins")}`) end)
		return function(n) state:setPath("coins", n, "game") end, stop
	end)
end)
define("value-holders (@rbxts)", function()
	local ValueHolder = rbxts("value-holders", "out").ValueHolder
	return stateOnly(function(show)
		local coins = ValueHolder.create(0)
		show("Coins: 0")
		coins.valueChanged:Connect(function(n) show(`Coins: {n}`) end)
		return function(n) coins:setValue(n) end, function() coins:destroy() end
	end)
end)

-- Builders: a function that makes an Instance from a table of properties and children. They
-- write a screen once and do not keep it in step, so they do the shop job only.
local function builder(make)
	return {
		shop = function(holder)
			local rows = {}
			for _, item in itemList() do
				table.insert(rows, make("Frame", {}, {
					make("TextLabel", { Text = item.name }),
					make("TextLabel", { Text = `{item.price} coins` }),
				}))
			end
			local root = make("Frame", { Parent = holder }, { make("TextLabel", { Text = "Shop" }), table.unpack(rows) })
			return function() root:Destroy() end
		end,
	}
end
define("make (@rbxts)", function()
	local Make = rbxts("make")
	return builder(function(class, props, children)
		props.Children = children
		return Make(class, props)
	end)
end)
define("altmake (@rbxts)", function()
	local Make = rbxts("altmake", "out").Make
	return builder(function(class, props, children)
		props.Children = children
		return Make(class, props)
	end)
end)
define("neomake (@rbxts)", function()
	local make = rbxts("neomake", "out").make
	return builder(function(class, props, children)
		props.children = children
		return make(class, props)
	end)
end)
define("objecat (@rbxts)", function()
	local objecat = rbxts("objecat", "out")
	return builder(function(class, props, children)
		local lower = { __children__ = children }
		for k, v in props do lower[string.lower(string.sub(k, 1, 1)) .. string.sub(k, 2)] = v end
		return objecat.create(class, lower)
	end)
end)
define("make-jsx (@rbxts)", function()
	local MakeJsx = rbxts("make-jsx", "src")
	return builder(function(class, props, children)
		local parent = props.Parent
		props.Parent = nil
		local instance = MakeJsx.createElement(class, props, table.unpack(children or {}))
		instance.Parent = parent
		return instance
	end)
end)

-- Chance binds Charm atoms to Instances the game makes: a function as a property is computed and
-- set again when an atom it read changes; setChildren makes and destroys children by key.
define("Chance", function()
	local Chance = require(Packages.Chance)
	local Charm = require(Packages.Charm)
	local function label(text)
		local l = Instance.new("TextLabel")
		l.Text = text
		return l
	end
	local function shop(items, holder)
		local root = Instance.new("Frame")
		label("Shop").Parent = root
		local destroy = Chance.fastHydrate(root, {
			Parent = holder,
			-- setChildren makes a child when a key appears and destroys it when the key goes; a
			-- new value at the same key does not make it again, so the price reads the list.
			Children = Chance.setChildren(items, function(item, key)
				local row = Instance.new("Frame")
				label(item.name).Parent = row
				local price = Instance.new("TextLabel")
				Chance.fastHydrate(price, { Text = function() return `{items()[key].price} coins` end })
				price.Parent = row
				return row
			end),
		})
		return function() destroy(); root:Destroy() end
	end
	return {
		shop = function(holder) return shop(Charm.atom(itemList()), holder) end,
		coins = function(holder)
			local coins = Charm.atom(0)
			local l = Instance.new("TextLabel")
			local destroy = Chance.fastHydrate(l, { Parent = holder, Text = function() return `Coins: {coins()}` end })
			return function(n) coins(n) end, function() destroy(); l:Destroy() end
		end,
		price = function(holder)
			local items = Charm.atom(itemList())
			return function(i, p) items(withPrice(items(), i, p)) end, shop(items, holder)
		end,
	}
end)
-- jello is immediate mode: the view runs on each step and widgets are kept by the lines that called
-- them; a step here is one frame.
define("jello", function()
	local jello = require(Packages.jello)
	local jroot = Instance.new("ScreenGui")
	jroot.Parent = game:GetService("StarterGui")
	jello.init({ parent = jroot, no_loop = true, no_gizmo = true })
	local view
	jello.connect(function() if view then view() end end)
	local function shop(items)
		return function()
			jello.window({ title = "Shop" }).with(function()
				for _, item in items() do
					jello.row().with(function()
						jello.text({ text = item.name })
						jello.text({ text = `{item.price} coins` })
					end)
				end
			end)
		end
	end
	return {
		immediate = true,
		root = function() return jroot end,
		shop = function()
			local list = itemList()
			view = shop(function() return list end)
			jello.step()
			return function() view = nil; jello.step() end
		end,
		coins = function()
			local coins = 0
			view = function() jello.window({ title = "Coins" }).with(function() jello.text({ text = `Coins: {coins}` }) end) end
			jello.step()
			return function(n) coins = n; jello.step() end, function() view = nil; jello.step() end
		end,
		price = function()
			local list = itemList()
			view = shop(function() return list end)
			jello.step()
			return function(i, p) if i then list = withPrice(list, i, p) end; jello.step() end, function() view = nil; jello.step() end
		end,
	}
end)
-- miu is immediate mode over a retained tree: each frame walks the view, keeps elements by id and
-- prunes the ones not visited.
define("miu", function()
	local Miu = require(Packages.miu)
	local Element, Portal = Miu.Element, Miu.Portal
	local function shop(items)
		return function()
			Element("Frame", { id = "shop" }, function()
				Element("TextLabel", { id = "title", Text = "Shop" })
				for _, item in items() do
					Element("Frame", { id = item.id }, function()
						Element("TextLabel", { id = "name", Text = item.name })
						Element("TextLabel", { id = "price", Text = `{item.price} coins` })
					end)
				end
			end)
		end
	end
	local function run(holder, view)
		local function frame() Portal(holder, "bench", view) end
		frame()
		return frame, function() Portal(holder, "bench") end
	end
	return {
		immediate = true,
		shop = function(holder)
			local list = itemList()
			local _, stop = run(holder, shop(function() return list end))
			return stop
		end,
		coins = function(holder)
			local coins = 0
			local frame, stop = run(holder, function() Element("TextLabel", { id = "coins", Text = `Coins: {coins}` }) end)
			return function(n) coins = n; frame() end, stop
		end,
		price = function(holder)
			local list = itemList()
			local frame, stop = run(holder, shop(function() return list end))
			return function(i, p) if i then list = withPrice(list, i, p) end; frame() end, stop
		end,
	}
end)

-- ink is immediate mode without widgets: the view returns shapes and text with their bounds, laid
-- out by plain functions, and a renderer writes them to pooled Instances, setting only what changed.
define("ink", function()
	local ink = require(Packages.ink)
	local STYLE = { size = 14, font = Enum.Font.SourceSans }
	local function shop(items)
		return function()
			local rows = { ink.text("Shop", STYLE) }
			for _, item in items() do
				table.insert(rows, ink.h_stack({ ink.text(item.name, STYLE), ink.text(`{item.price} coins`, STYLE) }, 8))
			end
			return ink.v_stack(rows, 4)
		end
	end
	local function run(holder, view)
		local target = Instance.new("Frame")
		target.Parent = holder
		local render, destroy = ink.mount(target, game:GetService("UserInputService"), view)
		render(1 / 60)
		return render, function() destroy(); target:Destroy() end
	end
	return {
		immediate = true,
		shop = function(holder)
			local list = itemList()
			local _, stop = run(holder, shop(function() return list end))
			return stop
		end,
		coins = function(holder)
			local coins = 0
			local render, stop = run(holder, function() return ink.text(`Coins: {coins}`, STYLE) end)
			return function(n) coins = n; render(1 / 60) end, stop
		end,
		price = function(holder)
			local list = itemList()
			local render, stop = run(holder, shop(function() return list end))
			return function(i, p) if i then list = withPrice(list, i, p) end; render(1 / 60) end, stop
		end,
	}
end)

-- solid (@rbxts) is SolidJS's model: a property given a getter is an effect that sets it again when
-- a signal it read changes. Its TypeScript transformer writes JSX as these createElement calls, with
-- trackable props through mergeProps and children as functions; the bench writes the same calls.
define("solid (@rbxts)", function()
	local signals = rbxts("signals", "out")
	local solid = Packages.node_modules["@rbxts"].solid.out
	local SOLID = TS.import(Packages, solid.rendering).default
	local InstanceContext = TS.import(Packages, solid.natives.createInstance).InstanceContext
	local ce, merge = SOLID.createElement, SOLID.mergeProps
	local function root(holder, view)
		local dispose
		signals.createRoot(function(d)
			dispose = d
			InstanceContext:populate(holder)
			view()
		end)
		return dispose
	end
	local function shop(items, holder)
		return root(holder, function()
			local kids = { function() ce("instTextLabel", { Text = "Shop" }) end }
			for i, item in items() do
				table.insert(kids, function()
					ce("instFrame", {}, function() ce("instTextLabel", { Text = item.name }) end, function()
						ce("instTextLabel", merge({ Text = function() return `{items()[i].price} coins` end }))
					end)
				end)
			end
			ce("instFrame", {}, table.unpack(kids))
		end)
	end
	return {
		shop = function(holder) return shop(signals.createSignal(itemList()), holder) end,
		coins = function(holder)
			local coins = signals.createSignal(0)
			local dispose = root(holder, function()
				ce("instTextLabel", merge({ Text = function() return `Coins: {coins()}` end }))
			end)
			return function(n) coins(n) end, dispose
		end,
		price = function(holder)
			local items = signals.createSignal(itemList())
			return function(i, p) items(withPrice(items(), i, p)) end, shop(items, holder)
		end,
	}
end)
-- yaruil (@rbxts) renders a component again when one of its signals is set, and writes the new
-- description over the mounted Instances.
define("yaruil (@rbxts)", function()
	local Y = rbxts("yaruil", "out").default
	local function ce(class, props, children) return Y.createElement(class, props, children or {}) end
	local function Shop(items)
		local children = { ce("TextLabel", { Text = "Shop" }) }
		for _, item in items do
			table.insert(children, ce("Frame", {}, {
				ce("TextLabel", { Text = item.name }),
				ce("TextLabel", { Text = `{item.price} coins` }),
			}))
		end
		return ce("Frame", {}, children)
	end
	return {
		shop = function(holder)
			local handle = Y.render(ce(function() return Shop(itemList()) end, {}), holder)
			return function() handle:unmount() end
		end,
		coins = function(holder)
			local set
			local handle = Y.render(ce(function()
				local coins = Y.createSignal(0)
				set = coins[2]
				return ce("TextLabel", { Text = `Coins: {coins[1]()}` })
			end, {}), holder)
			return function(n) set(n) end, function() handle:unmount() end
		end,
		price = function(holder)
			local get, set
			local handle = Y.render(ce(function()
				local items = Y.createSignal(itemList())
				get, set = items[1], items[2]
				return Shop(get())
			end, {}), holder)
			return function(i, p) set(withPrice(get(), i, p)) end, function() handle:unmount() end
		end,
	}
end)

-- Rivet: screens.rivet, written by Rivet's compiler at -O1 (screens.sh). A property that reads a
-- `var` is set again when the var changes; a `for` over a var keeps each row whose item is the same
-- and makes a changed row again. The shop and price jobs are the same function, as in Fusion.
define("Rivet", function()
	local R = require(Packages.Rivet)
	return {
		shop = function(holder)
			local root = R.shop(holder)
			return function() root:Destroy() end
		end,
		coins = function(holder)
			local label = R.coins_label(holder)
			return R.set_coins, function() label:Destroy() end
		end,
		price = function(holder)
			local root = R.shop(holder)
			return R.set_price, function() root:Destroy() end
		end,
	}
end)

-- Checks: a library that does not do the job is named and not timed.
-- Screens live under game, as in a game; on Roblox this is a server, where nothing is drawn.
local holder = Instance.new("ScreenGui")
holder.Parent = game:GetService("StarterGui")
-- A check lets a frame pass. The timed runs let deferred work run after each change but stay
-- inside the frame, so work a library does every frame is not in them: that is the idle job.
local function flush()
	if __standin then __frame() else task.wait() end
end
-- On Roblox a step defers the bench's thread once, so the deferred work a change queued runs
-- first. Roblox stops a chain of more than 80 defers inside one frame, so there a timed run does
-- at most 50 changes; the bench waits a frame between runs.
local step = if __standin then __flush else function()
	task.defer(coroutine.running())
	coroutine.yield()
end
local CHANGES = if __standin then 1000 else 50
local function texts(root)
	local seen = {}
	for _, d in root:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text then seen[d.Text] = (seen[d.Text] or 0) + 1 end
	end
	return seen
end
local function where(lib) return if lib.root then lib.root() else holder end

local ok = {}
for name, lib in libraries do
	if not chosen(name) then libraries[name] = nil; continue end
	ok[name] = {}
	local function check(job, f)
		if not lib[job] then return end
		local fine, why = xpcall(f, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
		if not fine then
			ok[name][job] = "error: " .. string.gsub(tostring(why), "\n.*", "")
			if TRACE then print(why) end
		end
		holder:ClearAllChildren()
		flush()
	end
	check("shop", function()
		local destroy = lib.shop(holder)
		flush()
		local seen = texts(where(lib))
		local good = seen["Item 1"] == 1 and seen[`{ITEMS} coins`] == 1 and seen["Item 25"] == 1
		destroy()
		flush()
		local left = {}
		for _, d in holder:GetDescendants() do if d:IsA("GuiObject") then table.insert(left, d.ClassName) end end
		if lib.root then left = {} end
		ok[name].shop = good and #left == 0 or `rows {good}, left {table.concat(left, " ")}`
	end)
	check("coins", function()
		local set, destroy = lib.coins(holder)
		set(41); flush(); set(42); flush()
		ok[name].coins = texts(where(lib))["Coins: 42"] == 1 or "label not updated"
		destroy()
	end)
	check("price", function()
		local set, destroy = lib.price(holder)
		flush()
		set(7, 1007); flush()
		local seen = texts(where(lib))
		ok[name].price = (seen["1007 coins"] == 1 and seen["8 coins"] == 1) or "price not updated"
		destroy()
	end)
	for job, result in ok[name] do
		if result ~= true then print(`check | {name} | {job}: {result}`) end
	end
	holder:ClearAllChildren()
end

if CHECKS then return end

local function list(job, make)
	local out = {}
	for name, lib in libraries do
		if lib[job] and ok[name][job] == true then table.insert(out, { name, make(lib) }) end
	end
	table.sort(out, function(a, b) return a[1] < b[1] end)
	return out
end

__bench("screens, build and take down a shop of 50 rows", 20, 9, list("shop", function(lib)
	return function(n)
		for _ = 1, n do
			local destroy = lib.shop(holder)
			step()
			destroy()
			step()
		end
	end
end))

-- The coins and price jobs time the changes only: before each run the library mounts, untimed,
-- and the last run's screen is taken down.
local current
local function timedChanges(job, title, n, change)
	local out = {}
	for name, lib in libraries do
		if lib[job] and ok[name][job] == true then
			local state = {}
			table.insert(out, {
				name,
				function(n)
					for i = 1, n do
						change(state.set, i)
						step()
					end
				end,
				function()
					if current then current(); step() end
					state.set, current = lib[job](holder)
					step()
				end,
			})
		end
	end
	table.sort(out, function(a, b) return a[1] < b[1] end)
	__bench(title, n, 9, out)
	if current then current(); step(); current = nil end
end

timedChanges("coins", "screens, one change of coins reaching its label", CHANGES, function(set, i) set(i) end)
timedChanges("price", "screens, one price changing in a mounted shop of 50", math.min(CHANGES, 100), function(set, i) set(i % ITEMS + 1, 1000 + i) end)

-- Idle: the mounted shop, and one frame in which nothing changed. The immediate-mode libraries
-- run the whole screen each frame, and Seam reads a bound state that has no Changed signal each
-- frame. Off Roblox only, since on Roblox a frame cannot be timed from a script: "by hand" is the
-- stand-in's own cost of a frame.
if __standin then
	local out = {}
	for name, lib in libraries do
		if lib.price and ok[name].price == true then
			local state = {}
			table.insert(out, {
				name,
				function(n)
					for _ = 1, n do
						if lib.immediate then state.set(nil, nil) end
						__frame()
					end
				end,
				function()
					if current then current(); __flush() end
					state.set, current = lib.price(holder)
					__flush()
				end,
			})
		end
	end
	table.sort(out, function(a, b) return a[1] < b[1] end)
	__bench("screens, one frame of the mounted shop with nothing changed", 100, 9, out)
	if current then current(); __flush(); current = nil end
end
