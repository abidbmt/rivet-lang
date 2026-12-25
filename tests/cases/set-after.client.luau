-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local UserInputService = game:GetService("UserInputService")
local rivet_shows = {
	rivet_set(), -- picking
	rivet_set(), -- picks
}

local picking: number = 1
local picks: {any} = {"a", "b"}
local warm: Color3 = Color3.fromRGB(255, 128, 0)

@native local function line(says: string)
	local _1 = Instance.new("TextLabel")
	_1.Text = says
	return _1
end

local function marked(says: string, picked: boolean)
	local text = Instance.new("TextLabel")
	text.Text = says
	text.TextTransparency = if picked then 0 else 0.5
	return text
end

@native local function row(says: string, chosen: boolean)
	return marked(says, chosen)
end

do
	local function _2()
		local gui = rivet_wait_kids(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"), "PlayerGui", "PlayerGui", "set-after.rivet:21")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Picks"
		local title = Instance.new("TextLabel")
		title.Text = "Picks"
		title.Parent = screengui
		title.TextColor3 = warm

		@native local function _3()
			local picks_len: number = #picks

			for i: number, it: string in picks do
				local shade: Color3 = if i == picking then warm else Color3.new(1, 1, 1)
				local text = line(it)
				text.Parent = screengui
				text.TextColor3 = shade
				text.Name = `{i} of {picks_len}`
				text.TextSize = title.AbsoluteSize.Y
				row(it, i == picking).Parent = screengui
			end
		end

		rivet_remake(screengui, _3, rivet_shows[2])

		local function _4()
			if picking > 1 then
				local more = Instance.new("TextLabel")
				more.Text = "More"
				more.Parent = screengui
				more.LayoutOrder = picking
			end
		end

		rivet_remake(screengui, _4, rivet_shows[1])
		local count = Instance.new("TextLabel")
		count.Parent = screengui
		count.Text = `{picking}`

		UserInputService.WindowFocused:Connect(rivet_thread("`on` at set-after.rivet:45", function()
			count.Text = `{picking}!`
		end, true))

		screengui.Parent = gui

		task.delay(60, rivet_thread("`after` at set-after.rivet:50", function()
			picking += 1
			rivet_show(rivet_shows[1])
			table.insert(picks, "c")
			rivet_show(rivet_shows[2])
			warm = Color3.new(1, 0, 0)
		end, true))
	end

	_2()
end
