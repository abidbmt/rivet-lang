import { Players, ReplicatedStorage } from "@rbxts/services";
import { InputActions } from "@rbxts/input-actions";

const Swing = ReplicatedStorage.WaitForChild("Swing") as RemoteEvent;
const Jar = ReplicatedStorage.WaitForChild("Jar") as RemoteEvent;

const Schema = InputActions.Schema({
	Fireflies: {
		Actions: {
			Swing: InputActions.Bool({ KeyboardAndMouse: Enum.KeyCode.MouseLeftButton, Gamepad: Enum.KeyCode.ButtonR2 }),
			Jar: InputActions.Bool({ KeyboardAndMouse: Enum.KeyCode.Q, Gamepad: Enum.KeyCode.ButtonY }),
			Scores: InputActions.Bool({ KeyboardAndMouse: Enum.KeyCode.B, Gamepad: Enum.KeyCode.ButtonX }),
		},
	},
});

const Input = InputActions.Create(Schema);
const actions = Input.Fireflies.Actions;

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

for (const [name, action] of pairs(actions)) {
	const button = new Instance("TextButton");
	button.Text = name;
	button.Size = new UDim2(0, 90, 0, 90);
	button.Parent = buttons;
	action.AttachButton(button);

	const label = new Instance("InputActionLabel");
	label.Size = new UDim2(0, 30, 0, 30);
	label.Parent = hints;
	action.AttachLabel(label);
}

const show = (device: InputActions.Device) => {
	hints.Visible = device !== "Touch";
	buttons.Visible = device === "Touch";
};

show(InputActions.PreferredDevice());
InputActions.PreferredDeviceChanged.Connect(show);

let open = false;

actions.Swing.Pressed.Connect(() => Swing.FireServer());
actions.Jar.Pressed.Connect(() => Jar.FireServer());
actions.Scores.Pressed.Connect(() => {
	open = !open;
});

export const showing = () => open; // bench
