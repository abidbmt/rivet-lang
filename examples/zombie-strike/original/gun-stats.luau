local GunScaling = require(game:GetService("ReplicatedStorage").Core.GunScaling)
local ArmorScaling = require(game:GetService("ReplicatedStorage").Core.ArmorScaling)
local names = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }

local function n(x)
	return string.format("%.6g", x)
end

for _, kind in ipairs({ "Pistol", "Rifle", "SMG", "Shotgun", "Sniper", "Crystal" }) do
	for _, level in ipairs({ 1, 10, 45, 70, 90 }) do
		for rarity = 1, 5 do
			local s = GunScaling.BaseStats(kind, level, rarity)
			print(string.format("        (.%s, %d, .%s, %s, %s, %s, %s, %d),", kind, level, names[rarity],
				n(s.Damage), n(s.CritChance), n(s.CritDamage), n(s.FireRate), s.Magazine))
		end
	end
end
print("--")
for _, level in ipairs({ 1, 10, 45, 70, 90 }) do
	for rarity = 1, 5 do
		print(string.format("        (%d, .%s, %d),", level, names[rarity], ArmorScaling.ArmorHealth(level, rarity)))
	end
end
