//! What follows the clock on a client's screens, by the `ScreenGui` it is
//! under, and what each frame spends on it.
//!
//! A `ScreenGui` whose `Enabled` is false shows nothing, so nothing that
//! follows the clock under it is worked out: it waits until the screen is
//! switched on, and is set before the picture that shows it. Which properties
//! and blocks may wait, `crate::luau`'s `hidden` says; every other follows
//! `rivet_always`.

/// The state of what waits. Each property or block that may is an entry, in
/// the list of the screen it is under, or in the world's where none is above
/// it; a property that is a row of its line's columns (`TICK`) is in that
/// screen's own columns of the line.
///
/// * A new one is put on its screen as the next frame begins, once it has a
///   parent. One that is in nothing yet goes on in the world's list, and is
///   looked for again every 30 frames.
/// * A screen is switched off when a frame finds it so. From then on it hears
///   two signals: `Enabled`, to be drawn before the picture when it is
///   switched on after Rivet's part of the frame, and `DescendantRemoving`,
///   for what is moved elsewhere while it is off.
/// * What is made inside a block that waits waits whole: a change it follows
///   is only noted while the screen is off, since the block around it, whose
///   list may be shorter now, has not run. When the screen is drawn, the
///   blocks and what they made run in the order they were made.
/// * `rivet_look` stands before a read by the game's own lines of something
///   that may be on a screen that is off: that screen is worked out first,
///   at most once a frame.
pub const HIDDEN: &str = r##"-- What follows the clock, by the screen it is on: while a ScreenGui is switched
-- off, nothing of it is worked out; as it is switched on, all of it is, before
-- the picture that shows it.
local rivet_clocked: any = nil
-- Whether what is made now is made by a block that waits with its screen.
local rivet_block = false
local rivet_ticking = false
local rivet_tick_gone: { () -> () } = {}
local rivet_tick_runs: { ({ { any } }) -> () } = {}
local function rivet_tick_end()
	rivet_ticking = false
	if #rivet_tick_gone > 0 then
		local gone = rivet_tick_gone
		rivet_tick_gone = {}
		for _, stop in gone do
			stop()
		end
	end
end
-- A row leaves its columns: the last one takes its place.
local function rivet_tick_out(list: { { any } }, at: number)
	local m = #list[1]
	for _, column in list do
		column[at] = column[m]
		column[m] = nil
	end
	if at ~= m then
		list[3][at][1] = at
	end
end
local function rivet_tick_line(k: number, list: { { any } })
	if #list[1] >= 32 then
		rivet_loop(rivet_tick_names[k], rivet_tick_runs[k], list)
	else
		rivet_tick_runs[k](list)
	end
end
local rivet_wait, rivet_quit, rivet_wait_row, rivet_look
local rivet_frame: () -> ()
do
	local function new_screen(gui: any): any
		return {
			gui = gui,
			off = false,
			at = 0, -- the frame it was last worked out in
			late = false, -- whether something on it was told while it was off
			runs = { list = {}, dead = 0 }, -- what runs every frame
			told = { list = {}, dead = 0 }, -- what a block that waits made, and only runs when told
			lines = {},
			links = {},
		}
	end
	local world = new_screen(nil)
	world.lines = rivet_ticks
	local screens: { any } = {}
	local of: { [Instance]: any } = {}
	local fresh: { any } = {} -- made since the last frame
	local loose: { [Instance]: boolean } = {} -- in nothing yet
	local running: any = nil -- the screen being worked out
	local frames, dark, count = 0, 0, 0
	-- The screen a thing is on, the world where no ScreenGui is above it, and
	-- nil while it is in nothing.
	local function where(x: any): any
		local gui = if x:IsA("LayerCollector") then x else x:FindFirstAncestorWhichIsA("LayerCollector")
		if gui == nil then
			return if x:IsDescendantOf(game) then world else nil
		elseif not gui:IsA("ScreenGui") then
			return world
		end
		local screen = of[gui]
		if screen == nil then
			screen = new_screen(gui)
			of[gui] = screen
			table.insert(screens, screen)
			gui.Destroying:Once(function()
				of[gui] = nil
				screens = table.clone(screens)
				table.remove(screens, table.find(screens, screen))
				if screen.off then
					dark -= 1
					for _, link in screen.links do
						link:Disconnect()
					end
				end
			end)
		end
		return screen
	end
	local function put(entry: any, screen: any)
		local bag = if entry.clock then screen.runs else screen.told
		entry.screen, entry.bag = screen, bag
		screen.late = screen.late or entry.late
		table.insert(bag.list, entry)
	end
	local function put_row(row: any, screen: any)
		local from, to = row.list, screen.lines[row.line]
		if to == nil then
			to = {}
			for k = 1, #from do
				to[k] = {}
			end
			screen.lines[row.line] = to
		end
		local at = row[1]
		local n = #to[1] + 1
		for k, column in from do
			to[k][n] = column[at]
		end
		rivet_tick_out(from, at)
		row[1], row.list = n, to
	end
	-- Runs what is on a screen, blocks before what they made, then the loop
	-- of each line of properties.
	local function draw(screen: any)
		running = screen
		screen.at = frames
		local list = screen.runs.list
		if screen.late then
			list = {}
			for _, bag in { screen.runs, screen.told } do
				for _, entry in bag.list do
					if not entry.gone and (entry.clock or entry.late) then
						table.insert(list, entry)
					end
				end
			end
			table.sort(list, function(a, b)
				return a.n < b.n
			end)
		end
		for i = 1, #list do
			local entry = list[i]
			if not entry.gone then
				entry.show()
			end
		end
		if screen.late then
			screen.late = false
			for _, entry in list do
				entry.late = nil
			end
		end
		rivet_ticking = true
		for k = 1, #rivet_tick_runs do
			local rows = screen.lines[k]
			if rows ~= nil and #rows[1] > 0 then
				rivet_tick_line(k, rows)
			end
		end
		rivet_tick_end()
		running = nil
	end
	local turn: (any, boolean) -> ()
	-- Works out a screen between two frames, for a line of the game that reads
	-- it, or as it is switched on. A stop in it is not that line's.
	local function catch_up(screen: any)
		if rivet_clock ~= nil or screen.at == frames then
			return
		end
		if screen.off and screen.gui.Enabled then
			turn(screen, false)
		end
		rivet_clock = workspace:GetServerTimeNow()
		local ok, message = pcall(draw, screen)
		rivet_clock, running = nil, nil
		if not ok then
			rivet_tick_end()
			task.spawn(rivet_thread("screens", error), message, 0)
		end
	end
	-- What is on `from` but no longer under it goes where it is now; with
	-- `left`, only those are looked at.
	local function move(from: any, left: { [Instance]: boolean }?)
		local to: { [any]: boolean } = {}
		local function goes(x: Instance): any
			if left ~= nil and not left[x] then
				return nil
			end
			local now = where(x)
			if now == nil then
				loose[x] = true
				now = world
			end
			if now == from then
				return nil
			end
			to[now] = true
			return now
		end
		for _, bag in { from.runs, from.told } do
			local stays = {}
			for _, entry in bag.list do
				if not entry.gone then
					local now = goes(entry.x)
					if now == nil then
						table.insert(stays, entry)
					else
						put(entry, now)
					end
				end
			end
			bag.list, bag.dead = stays, 0
		end
		for _, rows in from.lines do
			for i = #rows[1], 1, -1 do
				local row = rows[3][i]
				local now = if row.line ~= nil then goes(rows[1][i]) else nil
				if now ~= nil then
					put_row(row, now)
				end
			end
		end
		for screen in to do
			if not screen.off then
				screen.at = 0
				catch_up(screen)
			end
		end
	end
	function turn(screen: any, off: boolean)
		screen.off = off
		dark += if off then 1 else -1
		for _, link in screen.links do
			link:Disconnect()
		end
		screen.links = {}
		if not off then
			return
		end
		local gui = screen.gui
		local left: { [Instance]: boolean }? = nil
		screen.links = {
			gui:GetPropertyChangedSignal("Enabled"):Connect(function()
				if gui.Enabled then
					screen.at = 0
					catch_up(screen)
				end
			end),
			gui.DescendantRemoving:Connect(function(x)
				if left ~= nil then
					left[x] = true
					return
				end
				left = { [x] = true }
				task.defer(function()
					local all = left
					left = nil
					move(screen, all)
				end)
			end),
		}
		move(screen)
	end
	-- One that follows the clock, among `sets`, waits with its screen, and so
	-- does all that a block that waits makes. It gives what the other sets run.
	function rivet_wait(sets: { any }, show: any, x: Instance): (any, any)
		local inside = rivet_block
		for _, set in sets do
			inside = inside or set.block == true
		end
		local clock = false
		local at = table.find(sets, rivet_clocked)
		while at ~= nil do
			clock = true
			table.remove(sets, at)
			at = table.find(sets, rivet_clocked)
		end
		if not clock and not inside then
			return show, nil
		end
		count += 1
		local entry: any = { x = x, show = show, n = count, clock = clock }
		table.insert(fresh, entry)
		return function(item, field)
			local screen = entry.screen
			if screen ~= nil and screen.off and screen ~= running then
				entry.late, screen.late, screen.at = true, true, 0
			else
				show(item, field)
			end
		end, entry
	end
	function rivet_quit(entry: any)
		if entry == nil or entry.gone then
			return
		end
		entry.gone = true
		local bag = entry.bag
		if bag ~= nil then
			bag.dead += 1
			if bag.dead * 2 > #bag.list then
				local list = {}
				for _, other in bag.list do
					if not other.gone then
						table.insert(list, other)
					end
				end
				bag.list, bag.dead = list, 0
			end
		end
	end
	function rivet_wait_row(row: any, line: number)
		row.line = line
		table.insert(fresh, row)
	end
	function rivet_look(x: any): any
		if dark > 0 and rivet_clock == nil and x ~= nil then
			local gui = if x:IsA("LayerCollector") then x else x:FindFirstAncestorWhichIsA("LayerCollector")
			for _, screen in if gui ~= nil then { of[gui] } else screens do
				if screen.off and (gui ~= nil or screen.gui:IsDescendantOf(x)) then
					catch_up(screen)
				end
			end
		end
		return x
	end
	function rivet_frame()
		frames += 1
		running = nil
		-- A frame that stopped on an error ends its rows first.
		rivet_tick_end()
		if #fresh > 0 then
			local made = fresh
			fresh = {}
			for _, entry in made do
				local row = entry.line ~= nil
				if not entry.gone and (not row or entry[1] ~= nil) then
					local x = if row then entry.list[1][entry[1]] else entry.x
					local screen = where(x)
					if screen == nil then
						loose[x] = true
						screen = world
					end
					if not row then
						put(entry, screen)
					elseif screen ~= world then
						put_row(entry, screen)
					end
				end
			end
		end
		if frames % 30 == 0 and next(loose) ~= nil then
			local left = loose
			loose = {}
			move(world, left)
		end
		for _, screen in screens do
			if screen.off == screen.gui.Enabled then
				turn(screen, not screen.off)
			end
		end
		draw(world)
		for _, screen in screens do
			if not screen.off then
				draw(screen)
			end
		end
	end
end"##;

/// What a property or block that never waits follows, and the sets a call
/// gave it with the clock among them (`crate::luau`'s `hidden`).
pub const ALWAYS: &str = r##"-- What follows the clock whether its screen is on or not.
local rivet_always: any = rivet_set()
local function rivet_always_in(sets: { any }?): { any }?
	if sets == nil or table.find(sets, rivet_clocked) == nil then
		return sets
	end
	local out = {}
	for i, set in sets do
		out[i] = if set == rivet_clocked then rivet_always else set
	end
	return out
end"##;

/// What the screens cost, every frame: a frame of them is `screens` in the
/// MicroProfiler and the Developer Console, and stops and warns when it is
/// slow as any other thread does (`THREADS`). A long loop among them has its
/// place in the game's code for a label. The warning of a slow thread is
/// about one run, 4 ms; what every frame pays is told of from 1 ms on, 6 in
/// 100 of a frame at 60 a second on the computer it is seen on.
pub const COSTS: &str = r##"-- What each long loop took of these frames, by its place.
local rivet_loops: { [string]: number } = {}
local function rivet_loop(name: string, work: (...any) -> (), ...)
	local from = os.clock()
	if debug.profilebegin then
		debug.profilebegin(name)
	end
	local ok, message = pcall(work, ...)
	if debug.profileend then
		debug.profileend()
	end
	rivet_loops[name] = (rivet_loops[name] or 0) + os.clock() - from
	if not ok then
		error(message, 0)
	end
end
local rivet_spend: (number) -> ()
do
	local frames, slow, spent, told = 0, 0, 0, 0
	-- Said when nearly every one of 120 frames took over 1 ms for it, and
	-- again when it takes twice as long.
	function rivet_spend(took: number)
		frames += 1
		spent += took
		if took > 0.001 then
			slow += 1
		end
		if frames < 120 then
			return
		end
		local each = spent / frames
		if slow > 100 and each > 2 * told then
			told = each
			local most, place = spent / 2, ""
			for name, all in rivet_loops do
				if all > most then
					most, place = all, `, most of it the {name}`
				end
			end
			warn(string.format("slow: the screens take %.1f ms of every frame (a frame has 16.7 ms)%s", each * 1000, place))
		end
		frames, slow, spent = 0, 0, 0
		table.clear(rivet_loops)
	end
end"##;
