import { HttpService } from "@rbxts/services";

export const answer = HttpService.RequestAsync({ Url: "https://bank.example/coins", Headers: { "x-api-key": 12 } });
