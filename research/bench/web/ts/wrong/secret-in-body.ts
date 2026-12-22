import { HttpService } from "@rbxts/services";

const key = HttpService.GetSecret("bank_key");
export const answer = HttpService.RequestAsync({ Url: "https://bank.example/coins", Method: "POST", Body: key });
