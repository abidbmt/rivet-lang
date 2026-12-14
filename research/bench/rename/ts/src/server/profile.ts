const DataStoreService = game.GetService("DataStoreService");
const store = DataStoreService.GetDataStore("profiles");

export interface Profile {
	coins: number;
	level: number;
}

export function load(userId: number): Profile {
	const [saved] = store.GetAsync<Profile>(tostring(userId));
	return saved ?? { coins: 0, level: 1 };
}

export function save(userId: number, profile: Profile) {
	store.SetAsync(tostring(userId), profile);
}

export function reward(profile: Profile, amount: number) {
	profile.coins += amount;
}
