import { HttpService } from "@rbxts/services";

const answer = HttpService.RequestAsync({ Url: "https://bank.example/coins" });
export const coins = HttpService.JSONDecode(answer.Body).coins + 1;
