import { Result, ok, err } from "@rbxts/fp-source/out";
function buy(coins: number, price: number): Result<number, string> {
	return price > coins ? err("need more coins") : ok(coins - price);
}
buy(5, 9);
