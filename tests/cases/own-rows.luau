-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
@native local function row(i: number)
	local _1 = Instance.new("TextLabel")
	_1.Name = `Row{i}`
	_1.Text = `row {i}`
	return _1
end

local function panel(name: string)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.new(1, 0, 0, 30)

	do
		do
			local _2 = Instance.new("UIListLayout")
			_2.SortOrder = Enum.SortOrder.LayoutOrder
			_2.Parent = frame
		end
	end

	return frame
end

local function window(name: string)
	local first: number = 1
	local first_shows = rivet_set()
	local last: number = 3
	local last_shows = rivet_set()
	local list = panel(name)

	do
		@native local function _3()
			local function _4(i: number, _5)
				local _6 = row(i)
				_6.Parent = list
				rivet_made(_5, _6)
			end

			for i = first, last do
				rivet_row(i, _4)
			end
		end

		rivet_rows(list, _3, true, "deep", 0, first_shows, last_shows)
	end

	local function _7(top: number)
		first = top
		last = top + 2
		rivet_show_sets(nil, nil, first_shows, last_shows)
	end

	return list, _7
end

@native local function rows(list)
	local names: string = ""

	for i = 1, 12 do
		if list:FindFirstChild(`Row{i}`) ~= nil then
			names = `{names} {i}`
		end
	end

	return names
end

local a, scroll_a = window("A")
local b, scroll_b = window("B")
print(rows(a))
local kept = a:FindFirstChild("Row3")
local other = b:FindFirstChild("Row3")
scroll_a(2)
print(rows(a))
print(rows(b))
print(a:FindFirstChild("Row3") == kept)
print(b:FindFirstChild("Row3") == other)
print(#a:GetChildren())
scroll_b(10)
print(rows(b))
scroll_a(5)
print(rows(a))
