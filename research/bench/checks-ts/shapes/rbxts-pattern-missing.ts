import { match } from "@rbxts/rbxts-pattern";
type Shape = { type: "Circle"; r: number } | { type: "Rect"; w: number; h: number } | { type: "Empty" } | { type: "Tri"; b: number; h: number };
export function area(s: Shape): number {
	return match<Shape, number>(s)
		.with({ type: "Circle" }, ({ r }) => 3.14159 * r * r)
		.with({ type: "Rect" }, ({ w, h }) => w * h)
		.with({ type: "Empty" }, () => 0)
		.exhaustive();
}
