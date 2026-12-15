-- Rivet (hits.rivet, at -O1): `players_near(root.Position + look * 3, 3.5, except: [player])` once
-- when the swing starts, as game 23 (Summit) shoves. The bodies are the bench's test players.
return function(world, Packages)
	local program = require(Packages.Rivet)
	return {
		swing = function(blade, swinger, hit)
			return {
				start = function()
					local root = swinger:FindFirstChild("HumanoidRootPart") :: BasePart
					for _, player in program.near(root.Position + root.CFrame.LookVector * 3, 3.5, world.player_of(swinger)) do
						hit(player.Character)
					end
				end,
				stop = function() end,
			}
		end,
	}
end
