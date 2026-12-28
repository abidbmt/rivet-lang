-- The panel of Rivet's Studio plugin with the game's numbers. While `rivet
-- dev` runs it shows each number the game's files name, by file and in the
-- file's order, with a slider and the file's own comments. A number turned
-- here goes to `rivet dev`, which hands it to the match on the server and on
-- every player's screen, and writes it into its file (compiler/src/tune.rs).
--
-- A place made with `rivet place --sliders` has it too, with no `rivet dev`:
-- there it shows the few numbers the game chose, by their plain names, and
-- the others behind a button (compiler/src/tune/sliders.rs). Below them are
-- three buttons: Keep, Back, and Send, which asks once more before it does.

local Panel = {}

local ROW = 22
-- One of the few numbers a game chose: its name, and its slider below.
Panel.FEW = 2 * ROW + 6
local PAD = 8
-- With more numbers than this, each file starts closed.
local MANY = 60
local TEXT = 13
-- Studio lets a plugin make 500 requests a minute.
local EVERY = 0.2

-- What each number says when its change doesn't show at once.
local WHEN = {
	new = "in what is made next",
	part = "partly after a restart",
	start = "after a restart",
}

-- A number as the panel writes it: whole, or no longer than its slider's step.
function Panel.text(value: number, step: number?): string
	local text = string.format("%.10g", value)
	if step and step < 1 and math.abs(value) < 1e6 then
		local places = math.clamp(math.ceil(-math.log10(step) - 1e-9), 0, 10)
		text = string.format(`%.{places}f`, value)
		-- Typed finer than the step: shown as it is.
		if math.abs((tonumber(text) :: number) - value) > 1e-9 then
			text = string.format("%.10g", value)
		end
	end
	return if text == "-0" then "0" else text
end

-- The value at a share of the way along a slider, on one of its steps.
function Panel.at(item, share: number): number
	share = math.clamp(share, 0, 1)
	local value = item.low + (item.high - item.low) * share
	value = math.round(value / item.step) * item.step
	return tonumber(string.format("%.10g", math.clamp(value, item.low, item.high))) :: number
end

-- `Walking.walk_speed` as what it is in and its own name; `GUNS[2].damage`
-- is `damage` in `GUNS[2]`.
function Panel.split(name: string): (string, string)
	local at = string.find(name, "[%.%[][^%.%[]*$")
	if not at then
		return "", name
	end
	local own = string.sub(name, at)
	return string.sub(name, 1, at - 1), if string.sub(own, 1, 1) == "." then string.sub(own, 2) else own
end

-- Whether a number is among those searched for: every word is somewhere in
-- its name, its file or its comments.
function Panel.found(item, search: string): boolean
	local all = string.lower(`{item.name} {item.file} {item.above} {item.beside}`)
	for word in string.gmatch(string.lower(search), "%S+") do
		if not string.find(all, word, 1, true) then
			return false
		end
	end
	return true
end

-- `rivet dev`'s answer, kept: the list stays when the answer has none.
function Panel.take(state, said)
	state.seq = said.seq
	state.code = said.code
	state.playing = said.playing
	state.due = said.due
	state.other = said.other
	state.compares = said.other ~= nil
	-- Of a place with sliders: how many numbers are tried and not kept, how
	-- many kept ones and how many of all aren't the game's, and whether the
	-- last Back can be undone.
	state.tried, state.kept, state.turned = said.tried or 0, said.kept or 0, said.turned or 0
	state.undo = said.undo == true
	if said.list then
		state.list = said.list
		state.listed = said.listed
		-- `rivet dev` takes a number by its place in the code it was listed in.
		for _, item in said.list do
			item.code = said.code
		end
	end
	local values = {}
	for n, text in string.split(said.values, " ") do
		values[n] = tonumber(text)
	end
	state.values = values
end

local function color(name: string, or_: Color3): Color3
	local ok, found = pcall(function()
		return (settings() :: any).Studio.Theme:GetColor((Enum.StudioStyleGuideColor :: any)[name])
	end)
	return if ok then found else or_
end

local function colors()
	return {
		back = color("MainBackground", Color3.fromRGB(46, 46, 46)),
		line = color("Border", Color3.fromRGB(34, 34, 34)),
		field = color("InputFieldBackground", Color3.fromRGB(37, 37, 37)),
		text = color("MainText", Color3.fromRGB(204, 204, 204)),
		dim = color("DimmedText", Color3.fromRGB(140, 140, 140)),
		button = color("Button", Color3.fromRGB(60, 60, 60)),
		on = Color3.fromRGB(0, 120, 215),
		other = Color3.fromRGB(240, 170, 60),
	}
end

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local made: any = Instance.new(class :: any)
	for name, value in props do
		made[name] = value
	end
	made.Parent = parent
	return made
end

-- Draws the panel into `root`, a widget or any other place for a GUI.
-- `ask(path, body)` sends to `rivet dev`; `mouse()` is where the mouse is in
-- `root`; `key` says and changes the key that plays the other set. In a place
-- with sliders of its own, `few(count)` hears how many numbers show, or nil
-- for all of them, and `note` stands at the bottom.
function Panel.draw(root: Instance, tools)
	local own = tools.few ~= nil
	local names = if own then { "ours", "yours" } else { "A", "B" }
	local few = own
	local c = colors()
	if own then
		-- Over a game, not in Studio's own window: read at a glance.
		c.text, c.dim = Color3.fromRGB(235, 235, 235), Color3.fromRGB(190, 190, 190)
	end
	local state: any = { list = {}, values = {}, seq = 0, listed = 0 }
	local rows = {}
	local open: { [string]: boolean } = {}
	local first: { [string]: number } = {}
	local pulled = nil -- the number whose slider is held
	local drawn = state.list -- the list the rows show
	local draw

	local function label(props, parent): TextLabel
		local all = {
			BackgroundTransparency = 1,
			Font = Enum.Font.SourceSans,
			TextSize = TEXT + 2,
			TextColor3 = c.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
		for name, value in props do
			all[name] = value
		end
		return make("TextLabel", all, parent)
	end
	local function button(props, parent, clicked): TextButton
		local all = {
			BackgroundColor3 = c.button,
			BorderColor3 = c.line,
			Font = Enum.Font.SourceSans,
			TextSize = TEXT + 2,
			TextColor3 = c.text,
			AutoButtonColor = true,
		}
		for name, value in props do
			all[name] = value
		end
		local made = make("TextButton", all, parent)
		made.Activated:Connect(clicked)
		return made
	end

	local frame = make("Frame", {
		Name = "Numbers",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.back,
		BorderSizePixel = 0,
	}, root)

	local search = make("TextBox", {
		Name = "Search",
		Position = UDim2.fromOffset(PAD, PAD),
		Size = UDim2.new(1, -2 * PAD - 76, 0, ROW + 2),
		BackgroundColor3 = c.field,
		BorderColor3 = c.line,
		Font = Enum.Font.SourceSans,
		TextSize = TEXT + 2,
		TextColor3 = c.text,
		PlaceholderText = "Search",
		PlaceholderColor3 = c.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Text = "",
	}, frame)
	make("UIPadding", { PaddingLeft = UDim.new(0, 6) }, search)

	local restart = button({
		Name = "Restart",
		Position = UDim2.new(1, -PAD - 70, 0, PAD),
		Size = UDim2.fromOffset(70, ROW + 2),
		Text = "Restart",
		Visible = not own,
	}, frame, function()
		tools.ask("/restart", {})
	end)
	local title = label({
		Name = "Title",
		Position = UDim2.fromOffset(2 * PAD, PAD),
		Size = UDim2.new(1, -2 * PAD - 76, 0, ROW + 2),
		Font = Enum.Font.SourceSansBold,
		Text = "Pull until it feels right",
		Visible = few,
	}, frame)
	search.Visible = not few
	local more
	more = button({
		Name = "More",
		Position = UDim2.new(1, -PAD - 70, 0, PAD),
		Size = UDim2.fromOffset(70, ROW + 2),
		Text = "All",
		Visible = own,
	}, frame, function()
		few = not few
		more.Text = if few then "All" else "Few"
		title.Visible, search.Visible = few, not few
		draw()
	end)

	-- The two sets, and the key between them.
	local bar = make("Frame", {
		Position = UDim2.fromOffset(PAD, PAD + ROW + 8),
		Size = UDim2.new(1, -2 * PAD, 0, ROW),
		BackgroundTransparency = 1,
	}, frame)
	local sets = {}
	local wide = if own then 60 else 34
	for i, name in names do
		sets[name] = button({
			Name = name,
			Position = UDim2.fromOffset((i - 1) * wide, 0),
			Size = UDim2.fromOffset(wide, ROW),
			Text = name,
		}, bar, function()
			if state.playing ~= name then
				tools.ask("/compare", {})
			end
		end)
	end
	local keyButton
	keyButton = button({
		Name = "Key",
		Position = UDim2.fromOffset(76, 0),
		Size = UDim2.fromOffset(110, ROW),
		Text = `change: {tools.key()}`,
		Visible = not own,
	}, bar, function()
		keyButton.Text = `change: {tools.key(true)}`
	end)
	local only = button({
		Name = "Only",
		Position = UDim2.fromOffset(194, 0),
		Size = UDim2.fromOffset(90, ROW),
		Text = "keep only A",
		Visible = false,
	}, bar, function()
		tools.ask("/compare", { one = true })
	end)

	local foot: () -> ()
	if own then
		label({
			Name = "Which",
			Position = UDim2.fromOffset(2 * wide + PAD, 0),
			Size = UDim2.new(1, -2 * wide - PAD, 1, 0),
			TextColor3 = c.dim,
			Text = `{tools.key()} goes back and forth`,
		}, bar)
		label({
			Name = "Foot",
			Position = UDim2.new(0, 2 * PAD, 1, -ROW - 2),
			Size = UDim2.new(1, -3 * PAD, 0, ROW),
			TextColor3 = c.dim,
			Text = tools.note,
		}, frame)

		local low = make("Frame", {
			Position = UDim2.new(0, 2 * PAD, 1, -2 * ROW - 14),
			Size = UDim2.new(1, -4 * PAD, 0, ROW + 6),
			BackgroundTransparency = 1,
		}, frame)
		local function third(name: string, place: number, clicked)
			return button({
				Name = name,
				Position = UDim2.new(place / 3, if place == 0 then 0 else 4, 0, 0),
				Size = UDim2.new(1 / 3, if place == 0 then -4 else -8, 1, 0),
				Text = name,
			}, low, clicked)
		end
		-- When Send was pressed once, and for which numbers; and what was sent.
		-- A second press in the next 4 seconds sends, unless it is the other
		-- half of a double-click or the numbers are others by then.
		local pressed, asked, sent = 0, nil, nil
		local function sure(): boolean
			return asked == state.seq and os.clock() - pressed < 4
		end
		-- With the game's own playing, what is tried isn't what one sees.
		local function shown(): boolean
			return state.playing == "yours"
		end
		local keep = third("Keep", 0, function()
			if state.tried > 0 and shown() then
				tools.ask("/keep", {})
			end
		end)
		local back = third("Back", 1, function()
			if state.undo or state.turned > 0 or state.tried > 0 then
				tools.ask("/back", {})
			end
		end)
		local send_it
		send_it = third("Send", 2, function()
			if state.turned == 0 or not shown() then
				return
			elseif not sure() then
				pressed, asked = os.clock(), state.seq
				task.delay(4.1, foot)
			elseif os.clock() - pressed > 0.6 then
				asked, sent = nil, state.seq
				tools.ask("/send", {})
			end
			foot()
		end)
		function foot()
			local function ready(made, now: boolean)
				made.TextColor3 = if now then c.text else c.dim
				made.AutoButtonColor = now
			end
			local can = state.tried > 0 and shown()
			ready(keep, can)
			keep.BackgroundColor3 = if can then c.on else c.button
			keep.Text = if state.tried == 0 and state.turned > 0 then "Kept" else "Keep"
			ready(back, state.undo or state.turned > 0 or state.tried > 0)
			back.Text = if state.undo
				then "Undo"
				elseif state.tried > 0 and state.kept > 0 then "Back to kept"
				else "Back to the game's"
			ready(send_it, state.turned > 0 and shown())
			local asks = state.turned > 0 and shown() and sure()
			send_it.BackgroundColor3 = if asks then c.other else c.button
			send_it.TextColor3 = if asks then Color3.new(0, 0, 0) else send_it.TextColor3
			send_it.Text = if asks
				then `Send {state.turned} {if state.turned == 1 then "number" else "numbers"}?`
				elseif sent == state.seq then "Sent"
				else "Send to Claude"
		end
	end

	local list = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(0, PAD + 2 * ROW + 16),
		Size = UDim2.new(1, 0, 1, -(PAD + 2 * ROW + 16) - (if own then 2 * ROW + 20 else 0)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, frame)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local note = label({
		Name = "Note",
		Position = UDim2.new(0, PAD, 0, PAD + 2 * ROW + 20),
		Size = UDim2.new(1, -2 * PAD, 0, 60),
		TextColor3 = c.dim,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
	}, frame)

	-- Sends the newest of a number's values, no oftener than Studio allows,
	-- and always the last.
	local sending = {}
	local function send(item, value: number, done: boolean)
		state.values[item.n] = value
		if own and done then
			-- At once: Keep or Back may be pressed right after.
			sending[item.n] = nil
			tools.ask("/number", { code = item.code, n = item.n, value = value, done = true })
			return
		end
		local waiting = sending[item.n]
		sending[item.n] = { value = value, done = done }
		if waiting then
			return
		end
		task.spawn(function()
			while sending[item.n] do
				local now = sending[item.n]
				tools.ask("/number", { code = item.code, n = item.n, value = now.value, done = now.done })
				task.wait(if now.done then 0 else EVERY)
				if sending[item.n] == now then
					sending[item.n] = nil
				end
			end
		end)
	end

	local function show(row)
		local item = row.item
		local value = state.values[item.n] or 0
		local function share(v: number): number
			return math.clamp((v - item.low) / (item.high - item.low), 0, 1)
		end
		row.fill.Size = UDim2.fromScale(share(value), 1)
		row.knob.Position = UDim2.fromScale(share(value), 0.5)
		if not row.box:IsFocused() then
			row.box.Text = Panel.text(value, item.step)
		end
		local other = state.other and state.other[tostring(item.n)]
		row.other.Visible = other ~= nil
		if other then
			row.other.Position = UDim2.fromScale(share(other), 0.5)
		end
		local was = first[row.key]
		row.was.Visible = was ~= nil and was ~= value
		if was then
			row.was.Text = `was {Panel.text(was, item.step)}`
		end
	end

	local function pull(row)
		if pulled then
			return
		end
		local item = row.item
		pulled = item.n
		local track = row.track
		local last = nil
		while pulled == item.n and track.Parent do
			local x = tools.mouse()
			local value = Panel.at(item, (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1))
			if value ~= last then
				last = value
				send(item, value, false)
				show(row)
			end
			task.wait()
		end
		pulled = nil
		if last then
			send(item, last, true)
		end
		if drawn ~= state.list then
			draw()
		end
	end

	-- One of the few has its plain name on a line of its own, over its slider.
	local function add(item, order: number, name: string)
		local top = if few then ROW else 0
		local left = if few then UDim.new(0, 2 * PAD) else UDim.new(0.4, 6)
		local row: any = { item = item, key = `{item.file} {item.name}` }
		if first[row.key] == nil then
			first[row.key] = state.values[item.n]
		end
		local holder = make("Frame", {
			Name = item.name,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, if few then Panel.FEW else ROW),
			BackgroundTransparency = 1,
		}, list)
		local said = WHEN[item.when]
		if own then
			said = if few or item.when ~= "part" then nil else "in part"
		end
		label({
			Position = UDim2.fromOffset(2 * PAD, 0),
			Size = if few then UDim2.new(1, -3 * PAD, 0, ROW) else UDim2.new(0.4, -2 * PAD, 1, 0),
			Text = if said then `{name}  ({said})` elseif item.beside ~= "" and not few then `{name}  {item.beside}` else name,
		}, holder)
		-- A taller place to press than the line that is drawn.
		row.track = make("TextButton", {
			Name = "Track",
			Text = "",
			AutoButtonColor = false,
			Position = UDim2.new(left, UDim.new(0, top)),
			Size = UDim2.new(1 - left.Scale, -left.Offset - 60 - 60 - PAD, 0, ROW),
			BackgroundTransparency = 1,
		}, holder)
		local rail = make("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = c.field,
			BorderColor3 = c.line,
		}, row.track)
		row.fill = make("Frame", { BackgroundColor3 = c.on, BorderSizePixel = 0 }, rail)
		row.other = make("Frame", {
			Name = "Other",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(3, 14),
			BackgroundColor3 = c.other,
			BorderSizePixel = 0,
			Visible = false,
		}, rail)
		row.knob = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(8, 14),
			BackgroundColor3 = c.text,
			BorderSizePixel = 0,
		}, rail)
		row.box = make("TextBox", {
			Name = "Value",
			Position = UDim2.new(1, -PAD - 120, 0, top + 2),
			Size = UDim2.fromOffset(56, ROW - 4),
			BackgroundColor3 = c.field,
			BorderColor3 = c.line,
			Font = Enum.Font.SourceSans,
			TextSize = TEXT + 2,
			TextColor3 = c.text,
			ClearTextOnFocus = false,
			Text = "",
		}, holder)
		row.was = button({
			Name = "Was",
			Position = UDim2.new(1, -PAD - 60, 0, top + 2),
			Size = UDim2.fromOffset(60, ROW - 4),
			BackgroundTransparency = 1,
			TextColor3 = c.dim,
			Text = "",
			Visible = false,
		}, holder, function()
			send(item, first[row.key], true)
			show(row)
		end)

		row.track.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			local ended
			ended = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					ended:Disconnect()
					if pulled == item.n then
						pulled = nil
					end
				end
			end)
			pull(row)
		end)
		row.box.FocusLost:Connect(function()
			local value = tonumber(row.box.Text)
			-- The game named this one's ends, and may not work past them.
			if value and item.fixed then
				value = math.clamp(value, item.low, item.high)
			end
			if value and value ~= state.values[item.n] then
				send(item, if item.whole then math.round(value) else value, true)
			end
			show(row)
		end)
		table.insert(rows, row)
		show(row)
	end

	-- Every row again: the list changed, or what is searched for, or a file
	-- was opened or closed.
	function draw()
		drawn = state.list
		rows = {}
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if few then
			local chosen = {}
			for _, item in state.list do
				if item.says then
					chosen[item.rank] = item
				end
			end
			for order, item in chosen do
				add(item, order, item.says)
			end
			note.Visible = false
			tools.few(#chosen)
			return
		elseif own then
			tools.few(nil)
		end
		local order = 0
		local file, group, above = nil, nil, nil
		local shown = 0
		local function closed(name: string): boolean
			if search.Text ~= "" then
				return false
			elseif open[name] ~= nil then
				return not open[name]
			end
			return #state.list > MANY
		end
		for _, item in state.list do
			if not Panel.found(item, search.Text) then
				continue
			end
			shown += 1
			if item.file ~= file then
				file, group = item.file, nil
				local mine = item.file
				order += 1
				button({
					Name = mine,
					LayoutOrder = order,
					Size = UDim2.new(1, 0, 0, ROW + 4),
					Font = Enum.Font.SourceSansBold,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = `   {if closed(mine) then "+" else "-"}  {mine}`,
				}, list, function()
					open[mine] = closed(mine)
					draw()
				end)
			end
			if closed(item.file) then
				continue
			end
			local within, name = Panel.split(item.name)
			if within ~= group then
				group, above = within, nil
				if within ~= "" then
					order += 1
					label({
						LayoutOrder = order,
						Size = UDim2.new(1, 0, 0, ROW + 2),
						Font = Enum.Font.SourceSansBold,
						Text = `   {within}`,
					}, list)
				end
			end
			if item.above ~= "" and item.above ~= above then
				order += 1
				local told = label({
					LayoutOrder = order,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					TextSize = TEXT,
					TextColor3 = c.dim,
					TextWrapped = true,
					TextTruncate = Enum.TextTruncate.None,
					Text = item.above,
				}, list)
				make("UIPadding", {
					PaddingLeft = UDim.new(0, 2 * PAD),
					PaddingRight = UDim.new(0, PAD),
					PaddingTop = UDim.new(0, 5),
				}, told)
			end
			above = item.above
			order += 1
			add(item, order, name)
		end
		note.Visible = shown == 0
		note.Text = if #state.list == 0
			then "The numbers your game names show here: a top-level let, and a field's default."
			else "No number has that in its name, its file or its comments."
	end
	search:GetPropertyChangedSignal("Text"):Connect(draw)

	-- What `rivet dev` said, shown; nil when none runs for this place.
	return function(said)
		if said == nil then
			state.list = {}
			state.seq, state.listed = 0, 0
			draw()
			note.Text = "No `rivet dev` runs for this place. Start it in your game's folder."
			return state
		end
		Panel.take(state, said)
		for n, now in sending do
			state.values[n] = now.value
		end
		for name, set in sets do
			set.BackgroundColor3 = if state.playing == name then c.on else c.button
		end
		only.Visible = state.compares and not own
		only.Text = `keep only {state.playing}`
		restart.BackgroundColor3 = if state.due then c.on else c.button
		if own then
			foot()
		end
		-- A held slider keeps its row: the new list waits until it is let go.
		if drawn ~= state.list and pulled == nil then
			draw()
		else
			for _, row in rows do
				if row.item.n ~= pulled then
					show(row)
				end
			end
		end
		return state
	end
end

-- Gives the player the mouse and its pointer while `side`, which lies over the
-- game, is seen: a game that aims holds the one and hides the other. What the
-- game had is back once `side` is gone.
function Panel.free(side: GuiObject)
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local held, hidden, each = nil, false, nil
	side:GetPropertyChangedSignal("Visible"):Connect(function()
		if side.Visible and not each then
			-- Again each frame: the game may take it back, and gets what it
			-- asked for last.
			local function free()
				if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
					held = UserInputService.MouseBehavior
					UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				end
				if not UserInputService.MouseIconEnabled then
					hidden = true
					UserInputService.MouseIconEnabled = true
				end
			end
			free()
			each = RunService.RenderStepped:Connect(free)
		elseif not side.Visible and each then
			each:Disconnect()
			each = nil
			if held then
				UserInputService.MouseBehavior = held
			end
			if hidden then
				UserInputService.MouseIconEnabled = false
			end
			held, hidden = nil, false
		end
	end)
end

-- What changed between two answers, as a line for the player's screen.
function Panel.said(before, state): string?
	if before.playing ~= state.playing then
		return `{state.playing}`
	end
	local changed = {}
	for _, item in state.list do
		local value = state.values[item.n]
		if before.code == state.code and before.values[item.n] ~= value then
			table.insert(changed, `{item.name}  {Panel.text(value, item.step)}`)
		end
	end
	if #changed == 0 then
		return nil
	elseif #changed > 3 then
		return `{#changed} numbers changed`
	end
	return table.concat(changed, "\n")
end

return Panel
