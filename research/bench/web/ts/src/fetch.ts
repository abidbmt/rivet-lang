// @rbxts/fetch 1.1.4-a (Unlicense): `fetch(url, { headers })`, a Promise of a Response whose
// `json()` is a Promise of the body, as its README writes it.
import { fetch } from "@rbxts/fetch";

export = () => ({
	get: (url: string, key: Secret) => {
		const response = fetch(url, { headers: { "x-api-key": key as unknown as string } } as never).expect();
		if (!response.ok) throw `HTTP ${response.status}`;
		return (response.json().expect() as { coins: number }).coins;
	},
});
