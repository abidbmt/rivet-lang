// @rbxts/fetch-patched 1.1.4-a (phasenull, ISC): @rbxts/fetch with the line that encodes the
// whole address taken out, as its README says.
import { fetch } from "@rbxts/fetch-patched";

export = () => ({
	get: (url: string, key: Secret) => {
		const response = fetch(url, { headers: { "x-api-key": key as unknown as string } } as never).expect();
		if (!response.ok) throw `HTTP ${response.status}`;
		return (response.json().expect() as { coins: number }).coins;
	},
});
