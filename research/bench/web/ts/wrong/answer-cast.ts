import { HttpService } from "@rbxts/services";

const answer = HttpService.RequestAsync({ Url: "https://bank.example/coins" });
const data = HttpService.JSONDecode(answer.Body) as { coins: number };
export const coins = data.coins + 1;
