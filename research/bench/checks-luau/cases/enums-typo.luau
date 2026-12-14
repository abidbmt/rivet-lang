--!strict
-- The libraries are copied beside this file by cases.sh.
local enumerator = require("./enumerator")
local EnumList = require("./enumlist")
local Shape = enumerator("Shape", { "Circle", "Rect", "Empty" })
local ShapeList = EnumList.new("Shape", { "Circle", "Rect", "Empty" })
return { Shape.Circel, ShapeList.Circel }
