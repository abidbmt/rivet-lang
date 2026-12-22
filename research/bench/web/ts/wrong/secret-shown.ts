import { HttpService } from "@rbxts/services";

const key = HttpService.GetSecret("bank_key");
export const header = `Bearer ${key}`;
