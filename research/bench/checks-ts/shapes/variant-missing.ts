import { variantModule, fields, match, TypeNames, VariantOf } from "@rbxts/variant";
const Shape = variantModule({
	Circle: fields<{ r: number }>(),
	Rect: fields<{ w: number; h: number }>(),
	Empty: {},
	Tri: fields<{ b: number; h: number }>(),
});
type Shape<T extends TypeNames<typeof Shape> = undefined> = VariantOf<typeof Shape, T>;
export function area(s: Shape): number {
	return match(s, {
		Circle: ({ r }) => 3.14159 * r * r,
		Rect: ({ w, h }) => w * h,
		Empty: () => 0,
	});
}
export const made = [Shape.Circle({ r: 1 }), Shape.Rect({ w: 2, h: 3 }), Shape.Empty()];
