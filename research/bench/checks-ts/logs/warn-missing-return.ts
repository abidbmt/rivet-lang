export function price(item: string): number {
	if (item === "sword") {
		return 9;
	}
	warn(`no price for ${item}`);
}
