--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from row-places.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_owned = setmetatable({}, { __mode = "k" })

local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag

		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end

	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end

	return item
end

local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not rivet_same(v, b[k]) then
			return false
		end
	end

	for k in b do
		if a[k] == nil then
			return false
		end
	end

	return true
end

local rivet_scope: { any }? = nil

type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function rivet_show_each(set: RivetSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: string?, ...: RivetSet)
	local ran = {}

	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end

-- A set whose one function is a kept list's tells its `fast`, which the
-- compiler writes, that list's function for each field it sets again on one
-- item's row, and its rows by item: where the field is changed, that
-- function is called at once, or the row found and set there. Any other
-- function, or none, tells it no fields and no rows.
local rivet_fast: { [any]: { fields: { [string]: (any) -> () }, rows: { [any]: any } } } = setmetatable({}, { __mode = "k" }) :: any

local function rivet_one(set: any, one: ((any?, string?) -> ())?)
	set.one = one
	local tell = set.fast

	if tell ~= nil then
		local list = if one ~= nil then rivet_fast[one] else nil

		if list ~= nil then
			tell(list.fields, list.rows)
		else
			tell({}, nil)
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		rivet_one(set, if #set.list - set.dead == 1 then show else nil)
	end
end

local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end

			local one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						one = f
					end
				end
			end

			rivet_one(set, one)
		end
	end
end

local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
	show()
	local sets = { ... }
	rivet_join(sets, show)

	local function stop()
		rivet_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
end

local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer

		if not ok then
			error(err, 0)
		end

		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
	end

	-- What it made goes, with what the blocks inside it made since.
	local function clear()
		for _, stop in inner do
			stop()
		end

		table.clear(inner)

		for _, child in made do
			child:Destroy()
		end

		table.clear(made)
	end

	local function show()
		clear()
		run()
	end

	local function stop()
		rivet_leave(sets, show)
		clear()
	end

	rivet_join(sets, show)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end

	return out
end

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function rivet_made(row: { any }, instance: Instance)
	if row[3] == false then
		row[3] = instance
	elseif row[4] == false then
		row[4] = { instance }
	else
		table.insert(row[4], instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, patch: { [string]: (any, () -> ()) -> (any) -> () }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
	local rows = {}

	-- Each item's row, or false when the item has two.
	local by_item = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = size + 1, #r do
			r[i]()
		end

		local made = r[3]

		if made then
			drop(made, gone)
		end

		local more = r[4]

		if more then
			for _, child in more do
				drop(child, gone)
			end
		end
	end

	-- Whether a row was made for an item the same as this one.
	local function same(r, item: any): boolean
		if fields == nil then
			return rivet_same(r[1], item)
		end

		for j, field in fields do
			if r[4 + j] ~= item[field] then
				return false
			end
		end

		return true
	end

	local function all()
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		table.clear(by_item)

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local where = if place == nil then false else place
			local r = old[at]

			if r ~= nil and not taken[at] and r[2] == where and same(r, item) then
				taken[at] = true
			else
				r = nil

				for i, o in old do
					if not taken[i] and o[2] == where and same(o, item) then
						taken[i] = true
						r = o
						break
					end
				end

				if r == nil then
					r = table.create(size, false)

					if fields ~= nil then
						for j, field in fields do
							r[4 + j] = item[field]
						end
					else
						r[1] = if flat then table.clone(item) else rivet_copy(item, 0)
					end

					r[2] = where
					local outer = rivet_scope
					rivet_scope = r
					make(item, r, place)
					rivet_scope = outer

					if known ~= nil then
						for _, child in owner:GetChildren() do
							if not known[child] then
								known[child] = true
								rivet_made(r, child)
							end
						end
					end
				end
			end

			by_item[item] = if by_item[item] == nil then r else false
			new[at] = r
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
		rows = new

		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	-- Each field's function, made from `patch` with this list's rows: one
	-- item's field changed, so its row's properties that read it are set
	-- again, and the row stays. An item with no row, or two, runs it all.
	local fast: { [string]: (any) -> () }? = nil

	if patch ~= nil then
		fast = {}

		for field, make in patch do
			fast[field] = make(by_item, all)
		end
	end

	local function run(item: any?, field: string?)
		if field ~= nil and fast ~= nil then
			local f = fast[field]

			if f ~= nil then
				f(item)
				return
			end
		end

		all()
	end

	if fast ~= nil then
		rivet_fast[run] = { fields = fast, rows = by_item }
	end

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
		table.clear(by_item)
	end

	rivet_join(sets, run)
	all()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local rivet_shows = {
	rivet_set(), -- wares
	rivet_set(), -- coins
}

local wares: {any} = {}
local coins: number = 0

local function stall(holder)
	local folder = Instance.new("Folder")
	folder.Name = "Stall"

	do
		@native local function _1()
			local function _2(ware: {any}, _3)
				local frame_ = Instance.new("Frame")
				frame_.Name = ware.name
				_3[5] = frame_

				do
					do
						local _4 = Instance.new("TextLabel")
						_4.Name = "Price"
						_4.Text = `{ware.price} coins`
						_3[6] = _4
						_4.Parent = frame_
					end

					do
						local _5 = Instance.new("TextLabel")
						_5.Name = "Tag"
						_5.Text = `{ware.name}: {ware.price}`
						_3[7] = _5
						_5.Visible = ware.price > 0
						_5.Parent = frame_
					end

					do
						local _6 = Instance.new("TextLabel")
						_6.Name = "Coins"

						local function _7()
							_6.Text = `{coins} in hand`
						end

						rivet_follow(_6, _7, rivet_shows[2])
						_6.Parent = frame_
					end

					do
						if ware.stock == 0 then
							do
								local _8 = Instance.new("TextLabel")
								_8.Name = "Out"
								_8.Text = ware.name .. " sold out"
								_3[8] = _8
								_8.Parent = frame_
							end
						end
					end
				end

				frame_.Parent = folder
				rivet_made(_3, frame_)
			end

			for _, ware: {any} in wares do
				rivet_row(ware, _2)
			end
		end

		rivet_rows(folder, _1, true, "deep", 8, {
			name = function(_9, _10)
				return function(ware)
					local _11 = _9[ware]

					if _11 then
						_11[1].name = rivet_copy(ware.name, 1)
						local _12 = _11[5]

						if _12 then
							_12.Name = ware.name
						end

						local _13 = _11[7]

						if _13 then
							_13.Text = `{ware.name}: {ware.price}`
						end

						local _14 = _11[8]

						if _14 then
							_14.Text = ware.name .. " sold out"
						end
					else
						_10()
					end
				end
			end,
			price = function(_15, _16)
				return function(ware)
					local _17 = _15[ware]

					if _17 then
						_17[1].price = rivet_copy(ware.price, 1)
						local _18 = _17[6]

						if _18 then
							_18.Text = `{ware.price} coins`
						end

						local _19 = _17[7]

						if _19 then
							_19.Text = `{ware.name}: {ware.price}`
							_19.Visible = ware.price > 0
						end
					else
						_16()
					end
				end
			end,
			tags = function(_20, _21)
				return function(ware)
					local _22 = _20[ware]

					if _22 then
						_22[1].tags = rivet_copy(ware.tags, 1)
					else
						_21()
					end
				end
			end,
		}, rivet_shows[1])
	end

	folder.Parent = holder
	return folder
end

local function tags(holder)
	local folder_ = Instance.new("Folder")
	folder_.Name = "Tags"

	do
		@native local function _23()
			local function _24(ware: {any}, _25)
				local frame__ = Instance.new("Frame")
				frame__.Name = ware.name
				_25[5] = frame__

				do
					do
						local _26 = Instance.new("TextLabel")
						_26.Name = "Stock"
						_26.Text = `{ware.stock} left`
						_25[6] = _26
						_26.Parent = frame__
					end

					do
						local ware_price: number = ware.price

						for _, tag: string in ware.tags do
							do
								local _27 = Instance.new("TextLabel")
								_27.Name = tag
								_27.Text = `{tag}: {ware_price}`
								_27.Parent = frame__
							end
						end
					end
				end

				frame__.Parent = folder_
				rivet_made(_25, frame__)
			end

			for _, ware: {any} in wares do
				rivet_row(ware, _24)
			end
		end

		rivet_rows(folder_, _23, true, "deep", 6, {
			name = function(_28, _29)
				return function(ware)
					local _30 = _28[ware]

					if _30 then
						_30[1].name = rivet_copy(ware.name, 1)
						local _31 = _30[5]

						if _31 then
							_31.Name = ware.name
						end
					else
						_29()
					end
				end
			end,
			stock = function(_32, _33)
				return function(ware)
					local _34 = _32[ware]

					if _34 then
						_34[1].stock = rivet_copy(ware.stock, 1)
						local _35 = _34[6]

						if _35 then
							_35.Text = `{ware.stock} left`
						end
					else
						_33()
					end
				end
			end,
		}, rivet_shows[1])
	end

	folder_.Parent = holder
	return folder_
end

local function sizes(holder)
	local folder__ = Instance.new("Folder")
	folder__.Name = "Sizes"

	do
		@native local function _36()
			local function _37(ware: {any}, _38)
				local big: number = 2

				do
					local _39 = Instance.new("TextLabel")
					_39.Name = ware.name
					_38[5] = _39
					_39.Text = `{2}x {ware.price}`
					_39.Parent = folder__
					rivet_made(_38, _39)
				end
			end

			for _, ware: {any} in wares do
				rivet_row(ware, _37)
			end
		end

		rivet_rows(folder__, _36, true, "deep", 5, {
			name = function(_40, _41)
				return function(ware)
					local _42 = _40[ware]

					if _42 then
						_42[1].name = rivet_copy(ware.name, 1)
						local _43 = _42[5]

						if _43 then
							_43.Name = ware.name
						end
					else
						_41()
					end
				end
			end,
			stock = function(_44, _45)
				return function(ware)
					local _46 = _44[ware]

					if _46 then
						_46[1].stock = rivet_copy(ware.stock, 1)
					else
						_45()
					end
				end
			end,
			tags = function(_47, _48)
				return function(ware)
					local _49 = _47[ware]

					if _49 then
						_49[1].tags = rivet_copy(ware.tags, 1)
					else
						_48()
					end
				end
			end,
		}, rivet_shows[1])
	end

	folder__.Parent = holder
	return folder__
end

local function text(holder, row: string, name: string)
	local _51
	local it_
	local it = holder:FindFirstChild(row)

	if it ~= nil then
		it_ = it:FindFirstChild(name)
	else
		it_ = nil
	end

	if it_ ~= nil and not it_:IsA("TextLabel") then
		it_ = nil
	end

	if it_ ~= nil then
		_51 = it_.Text
	else
		_51 = nil
	end

	local _50 = _51

	if _50 == nil then
		_50 = "gone"
	end

	return _50
end

local function first_price(holder)
	local _52 = Instance.new("TextLabel")
	_52.Name = "First"

	local function _53()
		_52.Text = `first {(wares[1] or rivet_past_end(wares, 1)).price}`
	end

	rivet_follow(_52, _53, rivet_shows[1])
	_52.Parent = holder
	return _52
end

return nil
