-- playerzone 2.0.0 (gaymeowing/luauberries, MIT): a WHITELIST zone (every player but those
-- listed) of the part's CFrame and size. It calls back each frame a player's root is in it, with
-- no enter and no leave, so the adapter turns its calls into those. It tracks players
-- alone, so the bodies are the bench's test players' characters. A zone sees only characters that
-- spawn after it is made, so once the zone is made each body spawns again (CharacterRemoving,
-- CharacterAdded), deferred, out of the setup's time. It steps on PostSimulation (frames.luau).
return function(world, Packages)
	__bench_players = world.players
	local playerzone = require(Packages.playerzone)
	__bench_players = nil
	local RunService = game:GetService("RunService")
	return {
		watch = function(part, bodies, came, went)
			local now, before = {}, {}
			local zone = playerzone.create({
				cframe = part.CFrame,
				size = part.Size,
				type = "WHITELIST",
				callback = function(character)
					now[character] = true
				end,
			})
			task.defer(function()
				for _, body in bodies do
					local player = world.player_of(body)
					player.CharacterRemoving:Fire(body)
					player.CharacterAdded:Fire(body)
				end
			end)
			-- Each frame, once the library has called back (a deferred thread runs after every
			-- Heartbeat handler), what it called back is turned into comings and goings.
			local connection = RunService.Heartbeat:Connect(function()
				task.defer(function()
					for body in now do
						if not before[body] then
							came(body)
						end
					end
					for body in before do
						if not now[body] then
							went(body)
						end
					end
					before, now = now, {}
				end)
			end)
			return function()
				connection:Disconnect()
				playerzone.destroy(zone)
			end
		end,
	}
end
