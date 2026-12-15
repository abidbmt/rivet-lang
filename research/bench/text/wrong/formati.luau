--!strict
-- formati's README line, as written: a Format put in a string with `{}`, which its README says
-- writes it through __tostring.
local formati = require("./formati")
local f = formati.f

return `This is {f("formatted"):bold()} text!`
