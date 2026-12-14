import { Ok, Err, Result } from "@rbxts/oxalate";
function buy(coins: number, price: number): Result<number, string> {
	return price > coins ? Err("need more coins") : Ok(coins - price);
}
buy(5, 9);
