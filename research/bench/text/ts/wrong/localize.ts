// localize's typed keys, as its README: the English table's type given to Localize. Four slips:
// a misspelt key, a line given no count, a line given no `who`, and a tag left open in a line.
import { Localize } from "@rbxts/localize";

const english = {
	hatch: "<b>{{who}} hatched a Phoenix, 1 in {{odds, number}}",
	ready_one: "{{count}} egg ready",
	ready_other: "{{count}} eggs ready",
};
const spanish = {
	ready_one: "{{count}} huevo listo",
};

const i18n = new Localize<{ translations: { translation: typeof english } }>({
	language: "en_US",
	backend: { read: (language) => (language === "es_ES" ? spanish : english) },
});

export = [
	i18n.t("redy", { count: 3 }),
	i18n.t("ready"),
	i18n.t("hatch", { odds: 12345 }),
];
