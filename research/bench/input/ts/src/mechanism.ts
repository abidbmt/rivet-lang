import { Players, ReplicatedStorage, UserInputService } from "@rbxts/services";
import { InputManager, RawInput, StandardActionBuilder } from "@rbxts/mechanism";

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

const input = new InputManager();
const labels = new Map<string, { label: TextLabel; keyboard: RawInput; gamepad: RawInput }>();
let open = false;

function control(name: string, keyboard: RawInput, gamepad: RawInput, act: () => void) {
	const action = new StandardActionBuilder(keyboard, gamepad);
	action.activated.Connect(act);
	input.bind(action);

	const button = new Instance("TextButton");
	button.Text = name;
	button.Size = new UDim2(0, 90, 0, 90);
	button.Parent = buttons;
	button.Activated.Connect(act);

	const label = new Instance("TextLabel");
	label.Size = new UDim2(1, 0, 0, 30);
	label.BackgroundTransparency = 1;
	label.Parent = hints;
	labels.set(name, { label, keyboard, gamepad });
}

control("Swing", "MouseButton1", "ButtonR2", () => Swing.FireServer());
control("Jar", "Q", "ButtonY", () => Jar.FireServer());
control("Scores", "B", "ButtonX", () => (open = !open));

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
