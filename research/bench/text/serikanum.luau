-- SerikaNum 1.6.1 (evilbocchi, MIT), AlyaNum's faster sibling, as its introduction: an `OnoeNum`
-- made from a number, written with a suffix by `:toSuffix()`.
return function(Packages)
	local OnoeNum = require(Packages.SerikaNum).OnoeNum
	return {
		short = function(n: number): string
			return OnoeNum.new(n):toSuffix()
		end,
	}
end
