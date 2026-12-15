// @rbxts/roblox-supabase 0.1.0-alpha.6 (Waffle0823, MIT): every query goes through
// `SupabaseRequest.request<T>({ method, path })`, a Promise of `{ status, data, error, count }`.
import SupabaseRequest from "@rbxts/roblox-supabase/out/request/SupabaseRequest";

export = () => ({
	get: (url: string, key: Secret) => {
		const [base, path] = url.match("^(%a+://[^/]+)(/.*)$") as unknown as LuaTuple<[string, string]>;
		const answer = new SupabaseRequest(base, key).request<{ coins: number }>({ method: "GET", path }).expect();
		if (answer.error !== undefined || answer.data === undefined) throw `HTTP ${answer.status}`;
		return answer.data.coins;
	},
});
