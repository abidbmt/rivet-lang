-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Record = rivet_saved("Record", function()
	return {rounds = 0, warned = 0}
end, {
	{"rounds", "int", nil},
	{"warned", "int", nil},
}, false)

local restart_in: number = -1

game.ServerRestartScheduled:Connect(rivet_thread("`on` at restart.rivet:8", @native function(at: DateTime, source, attributes)
	restart_in = at.UnixTimestamp - DateTime.now().UnixTimestamp

	if source == Enum.CloseReason.RobloxMaintenance then
		rivet_logs:Output("Roblox restarts this server in {restart_in} s", { restart_in = restart_in })
	end

	for _, player in rivet_playing() do
		local record: {any} = Record.saves[player]

		if record == nil then
			continue
		end

		record.warned += 1
	end
end, true))

rivet_saved_start({Record})
