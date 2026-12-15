// The collection's most common way to put commas in a number, as commas.luau.
export = (n: number): string => {
	let formatted = tostring(n);
	for (;;) {
		const [grouped, k] = formatted.gsub("^(-?%d+)(%d%d%d)", "%1,%2");
		formatted = grouped;
		if (k === 0) return formatted;
	}
};
