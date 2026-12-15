// cmove (IrishFix's @rbxts/cmove-wrapper, 1.0.0): a camera of its own, Scriptable, that follows the
// character within 12.5 studs and looks at its head, stepping aside from walls, as its README's
// quick start sets it up.
import { CMover, CMoveWrapper } from "@rbxts/cmove-wrapper";

interface Ctx {
	character: Model;
	camera: Camera;
	start_player_module: () => unknown;
}

export = (ctx: Ctx) => {
	ctx.start_player_module();
	const root = ctx.character.WaitForChild("HumanoidRootPart") as BasePart;
	const head = ctx.character.WaitForChild("Head") as BasePart;
	const mover = new CMover(ctx.camera, true);
	mover.OcclusionReaction = CMoveWrapper.OcclusionReaction.Avoid;
	mover.SetOcclusionCheckIgnore(CMoveWrapper.OcclusionIgnoreTarget.All, [ctx.character], true);
	mover.FollowPosition(root, 12.5);
	mover.LookAt(head);
	mover.Active = true;
	mover.OcclusionCheckActive = true;
};
