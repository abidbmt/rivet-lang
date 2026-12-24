# `test` and `expect`

A check beside the code it checks, run by `rivet test`. [Tests](../tour/14-tests.md)

```luau,before
return function()
	describe("pickSide", function()
		it("puts a newcomer on the smaller side", function()
			expect(pickSide(3, 2)).to.equal("Blue")
		end)
	end)
end
```

```rivet,new
fn pick_side(red: int, blue: int) -> string {
    if red < blue { "Red" } else { "Blue" }
}

test("a newcomer joins the smaller side") {
    expect(pick_side(3, 2) == "Blue")
}
```
