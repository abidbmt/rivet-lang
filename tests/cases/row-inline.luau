--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from row-inline.rivet at -O1. Edit the Rivet file, not this one.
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
	rivet_set(), -- deals
}

local rivet_wares_rows: { [any]: any }? = nil

rivet_shows[1].fast = function(fast, rows)
	rivet_wares_rows = rows
end

local rivet_deals_off: ((any) -> ())? = nil

rivet_shows[2].fast = function(fast, rows)
	rivet_deals_off = fast.off
end

local off_sign
local wares: {any} = {}
local deals: {any} = {}

local function reprice(i: number, price: number)
	(wares[i] or rivet_past_end(wares, i)).price = price

	do
		local ware: {any} = wares[i]
		local _1 = if rivet_wares_rows ~= nil then rivet_wares_rows[ware] else nil

		if _1 then
			_1[6] = ware.price
			local _2 = _1[8]

			if _2 then
				_2.Text = `{ware.price} coins`
			end

			local _3 = _1[9]

			if _3 then
				_3.Text = `{ware.name}: {ware.price}`
				_3.Visible = ware.price > 0
			end
		else
			rivet_show(rivet_shows[1], ware, "price")
		end
	end
end

local function cut(i: number, off: number)
	(deals[i] or rivet_past_end(deals, i)).off = off
	local _4 = deals[i]

	if rivet_deals_off ~= nil then
		rivet_deals_off(_4)
	else
		rivet_show(rivet_shows[2], _4, "off")
	end
end

local function stall(holder)
	local folder = Instance.new("Folder")
	folder.Name = "Stall"

	do
		@native local function _5()
			local function _6(ware: {any}, _7)
				local frame_ = Instance.new("Frame")
				frame_.Name = ware.name
				_7[7] = frame_

				do
					do
						local _8 = Instance.new("TextLabel")
						_8.Name = "Price"
						_8.Text = `{ware.price} coins`
						_7[8] = _8
						_8.Parent = frame_
					end

					do
						local _9 = Instance.new("TextLabel")
						_9.Name = "Tag"
						_9.Text = `{ware.name}: {ware.price}`
						_7[9] = _9
						_9.Visible = ware.price > 0
						_9.Parent = frame_
					end
				end

				frame_.Parent = folder
				rivet_made(_7, frame_)
			end

			for _, ware: {any} in wares do
				rivet_row(ware, _6)
			end
		end

		rivet_rows(folder, _5, true, {"name", "price"}, 9, {
			name = function(_10, _11)
				return function(ware)
					local _12 = _10[ware]

					if _12 then
						_12[5] = ware.name
						local _13 = _12[7]

						if _13 then
							_13.Name = ware.name
						end

						local _14 = _12[9]

						if _14 then
							_14.Text = `{ware.name}: {ware.price}`
						end
					else
						_11()
					end
				end
			end,
			price = function(_15, _16)
				return function(ware)
					local _17 = _15[ware]

					if _17 then
						_17[6] = ware.price
						local _18 = _17[8]

						if _18 then
							_18.Text = `{ware.price} coins`
						end

						local _19 = _17[9]

						if _19 then
							_19.Text = `{ware.name}: {ware.price}`
							_19.Visible = ware.price > 0
						end
					else
						_16()
					end
				end
			end,
		}, rivet_shows[1])
	end

	folder.Parent = holder
	return folder
end

local function board(holder)
	local folder_ = Instance.new("Folder")
	folder_.Name = "Board"

	do
		@native local function _20()
			local function _21(deal: {any}, _22)
				do
					local _23 = Instance.new("TextLabel")
					_23.Name = deal.name
					_22[7] = _23

					do
						local deal_off: number = deal.off
						_23.Text = `{deal_off}{off_sign(deal_off)}`
					end

					_23.Parent = folder_
					rivet_made(_22, _23)
				end
			end

			for _, deal: {any} in deals do
				rivet_row(deal, _21)
			end
		end

		rivet_rows(folder_, _20, true, {"name", "off"}, 7, {
			name = function(_24, _25)
				return function(deal)
					local _26 = _24[deal]

					if _26 then
						_26[5] = deal.name
						local _27 = _26[7]

						if _27 then
							_27.Name = deal.name
						end
					else
						_25()
					end
				end
			end,
			off = function(_28, _29)
				return function(deal)
					local _30 = _28[deal]

					if _30 then
						_30[6] = deal.off
						local _31 = _30[7]

						if _31 then
							local deal_off: number = deal.off
							_31.Text = `{deal_off}{off_sign(deal_off)}`
						end
					else
						_29()
					end
				end
			end,
		}, rivet_shows[2])
	end

	folder_.Parent = holder
	return folder_
end

function off_sign(off: number)
	return if off >= 50 then "% off, half or more" else "% off"
end

local function first_price(holder)
	local _32 = Instance.new("TextLabel")
	_32.Name = "First"

	local function _33()
		_32.Text = `first {(wares[1] or rivet_past_end(wares, 1)).price}`
	end

	rivet_follow(_32, _33, rivet_shows[1])
	_32.Parent = holder
	return _32
end

local function text(holder, row: string, name: string)
	local _35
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
		_35 = it_.Text
	else
		_35 = nil
	end

	local _34 = _35

	if _34 == nil then
		_34 = "gone"
	end

	return _34
end

return nil
