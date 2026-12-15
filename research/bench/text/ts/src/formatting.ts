// @rbxts/formatting 1.0.3 (R-unic, ISC), as its README: `commaFormat(n)` puts in commas,
// `abbreviate(n)` gives `1M`, three decimals at most.
import { abbreviate, commaFormat } from "@rbxts/formatting";

export = () => ({
	grouped: (n: number) => commaFormat(n),
	short: (n: number) => abbreviate(n),
});
