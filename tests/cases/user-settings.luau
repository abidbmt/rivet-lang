--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from user-settings.av at -O1. Edit the Anvil file, not this one.
local loop_off: boolean = UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
local quality = UserSettings():GetService("UserGameSettings")
print(loop_off)
print(quality.Name)
return nil
