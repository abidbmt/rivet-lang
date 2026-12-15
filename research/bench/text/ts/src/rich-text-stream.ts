// @rbxts/rich-text-stream 2.1.3 (synergence, ISC; the repository is at 2.1.2, with the same
// code), as its README: `rich()` starts a stream, `.add(text)` adds text and `.addEscaped(text)`
// adds a player's text escaped, and each tag's method (`.bold()`, `.fontColor("#FFD700")`) puts
// the text added last inside it; tostring writes it. It has no numbers: the line's is grouped the
// collection's way (ts-commas.ts).
import rich from "@rbxts/rich-text-stream";
import commas from "./ts-commas";

export = () => ({
	rich: (who: string, odds: number) =>
		tostring(
			rich()
				.addEscaped(who)
				.bold()
				.add(" hatched ")
				.add("a Phoenix")
				.fontColor("#FFD700")
				.add(`, 1 in ${commas(odds)}`),
		),
});
