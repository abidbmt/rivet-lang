import { Players, ReplicatedStorage, UserInputService } from "@rbxts/services";
import { Actions, Context } from "@rbxts/gamejoy";

const Swing = ReplicatedStorage.WaitForChild("Swing") as RemoteEvent;
const Jar = ReplicatedStorage.WaitForChild("Jar") as RemoteEvent;

const gui = new Instance("ScreenGui");
gui.Name = "Controls";
gui.ResetOnSpawn = false;
gui.Parent = Players.LocalPlayer.WaitForChild("PlayerGui");

const hints = new Instance("Frame");
hints.Size = new UDim2(0, 220, 0, 102);
hints.Position = new UDim2(0, 16, 1, -118);
hints.BackgroundTransparency = 1;
hints.Parent = gui;
new Instance("UIListLayout").Parent = hints;

const buttons = new Instance("Frame");
buttons.Size = new UDim2(0, 90, 0, 290);
buttons.Position = new UDim2(1, -106, 1, -306);
buttons.BackgroundTransparency = 1;
buttons.Parent = gui;
new Instance("UIListLayout").Parent = buttons;

const context = new Context();
const labels = new Map<string, { label: TextLabel; keyboard: string; gamepad: string }>();
let open = false;

function control(name: string, keyboard: "MouseButton1" | "Q" | "B", gamepad: "ButtonR2" | "ButtonY" | "ButtonX", act: () => void) {
	const button = new Instance("TextButton");
	button.Text = name;
	button.Size = new UDim2(0, 90, 0, 90);
	button.Parent = buttons;
	const tap = new Actions.Manual();
	button.Activated.Connect(() => tap.Trigger());

	context.Bind([keyboard, gamepad, tap], act);

	const label = new Instance("TextLabel");
	label.Size = new UDim2(1, 0, 0, 30);
	label.BackgroundTransparency = 1;
	label.Parent = hints;
	labels.set(name, { label, keyboard, gamepad });
}

control("Swing", "MouseButton1", "ButtonR2", () => Swing.FireServer());
control("Jar", "Q", "ButtonY", () => Jar.FireServer());
control("Scores", "B", "ButtonX", () => {
	open = !open;
});

function show() {
	const preferred = UserInputService.PreferredInput;
	hints.Visible = preferred !== Enum.PreferredInput.Touch;
	buttons.Visible = preferred === Enum.PreferredInput.Touch;
	for (const [, { label, keyboard, gamepad }] of labels) {
		label.Text = preferred === Enum.PreferredInput.Gamepad ? gamepad : keyboard;
	}
}

show();
UserInputService.GetPropertyChangedSignal("PreferredInput").Connect(show);

export const showing = () => open; // bench
export const hint = () => labels.get("Swing")!.label.Text; // bench
