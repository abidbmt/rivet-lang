-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local loop_off: boolean = UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
local quality = UserSettings():GetService("UserGameSettings")
print(loop_off)
print(quality.Name)
