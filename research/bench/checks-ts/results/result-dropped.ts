import { Ok, Err } from "@rbxts/result";
function buy(coins: number, price: number): Ok<number, string> | Err<number, string> {
	return price > coins ? new Err("need more coins") : new Ok(coins - price);
}
buy(5, 9);
