import { Result } from "@rbxts/rust-classes";
function buy(coins: number, price: number): Result<number, string> {
	return price > coins ? Result.err("need more coins") : Result.ok(coins - price);
}
buy(5, 9);
