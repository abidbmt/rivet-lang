-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local TextChatService = game:GetService("TextChatService")
local GOLD: Color3 = Color3.fromRGB(255, 219, 12)

local function general()
	local channels = TextChatService:FindFirstChild("TextChannels")

	if channels == nil then
		return nil
	end

	local _1 = channels:FindFirstChild("RBXGeneral")
	if _1 ~= nil and not _1:IsA("TextChannel") then _1 = nil end
	return _1
end

local function leveled(name: string, level: number)
	local channel = general()

	if channel == nil then
		return
	end

	local line: string = `<font color="{rivet_hex(GOLD)}"><b>{rivet_rich(name)}</b> has reached Lvl.{level}!</font>`
	channel:DisplaySystemMessage(line)
	channel:DisplaySystemMessage(`<i>{rivet_rich(name)}</i> waves`, "Wave")
	channel:DisplaySystemMessage(rivet_rich(name))
end

local function shown(message)
	return `<b>{message.PrefixText}</b> {message.Text}`
end

do
	TextChatService.MessageReceived:Connect(rivet_thread("`on` at rich-chat.rivet:21", function(message)
		message.PrefixText = `<font color="{rivet_hex(GOLD)}">[VIP]</font> {message.PrefixText}`

		do
			local _2 = Instance.new("TextLabel")
			_2.AutoLocalize = false
			_2.RichText = true
			_2.Text = shown(message)
			local _3
			local it = Players.LocalPlayer

			if it ~= nil then
				_3 = rivet_child(it, "PlayerGui", "PlayerGui")
			else
				_3 = nil
			end

			_2.Parent = _3
		end

		TextChatService:DisplayBubble(workspace, message.Text)
	end, true))

	leveled("<Ana>", 12)
end
