--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from user-settings.rivet at -O1. Edit the Rivet file, not this one.
local loop_off: boolean = UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
local quality = UserSettings():GetService("UserGameSettings")
print(loop_off)
print(quality.Name)
return nil
