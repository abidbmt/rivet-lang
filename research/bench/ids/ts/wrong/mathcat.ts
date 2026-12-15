// The slip, with @rbxts/mathcat: degrees where radians go, since radians are numbers too.
import { degreesToRadians } from "@rbxts/mathcat";

const turn = 90;
const part = new Instance("Part");
part.CFrame = part.CFrame.mul(CFrame.Angles(0, turn, 0));
part.CFrame = part.CFrame.mul(CFrame.Angles(0, degreesToRadians(degreesToRadians(turn)), 0));
export {};
