--!strict
-- typeforge: types made from other types.
local typeforge = require("./typeforge")
type Save = { coins: number, name: string }

type Patch = typeforge.Partial<Save>
local patch: Patch = { coins = 3 }
local badPatch: Patch = { coins = "three" } -- wrong: coins is a number

type NoName = typeforge.Omit<Save, "name">
local noName: NoName = { coins = 1 }
local named: NoName = { coins = 1, name = "Ana" } -- wrong: name was taken out
