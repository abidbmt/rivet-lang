// @rbxts/tool_pack 2.1.10 (Velover, MIT): `HttpTools.FetchJSONFromLink<T>(link)` gives whether it
// worked and the body decoded, cast to T. It sends no headers, so a key goes nowhere.
import { HttpTools } from "@rbxts/tool_pack";

export = () => ({
	get: (url: string, key: Secret) => {
		const [ok, data] = HttpTools.FetchJSONFromLink<{ coins: number }>(url);
		if (!ok) throw "FetchJSONFromLink gave false";
		return data!.coins;
	},
});
