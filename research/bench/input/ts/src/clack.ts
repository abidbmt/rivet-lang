import { Players, ReplicatedStorage } from "@rbxts/services";
import { Clack, Gamepad, Keyboard, Mouse, Prefer } from "@rbxts/clack";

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

const KEYS = {
	Swing: { keyboard: Enum.UserInputType.MouseButton1, gamepad: Enum.KeyCode.ButtonR2 },
	Jar: { keyboard: Enum.KeyCode.Q, gamepad: Enum.KeyCode.ButtonY },
	Scores: { keyboard: Enum.KeyCode.B, gamepad: Enum.KeyCode.ButtonX },
};

type Name = keyof typeof KEYS;

let open = false;

function act(name: Name) {
	if (name === "Swing") {
		Swing.FireServer();
	} else if (name === "Jar") {
		Jar.FireServer();
	} else {
		open = !open;
	}
}

const mouse = new Mouse();
const keyboard = new Keyboard();
const gamepad = new Gamepad();
const prefer = new Prefer();

mouse.getButtonDownSignal(Enum.UserInputType.MouseButton1).Connect(() => act("Swing"));

keyboard.keyDown.Connect((key, processed) => {
	if (processed) return;
	for (const [name, keys] of pairs(KEYS)) {
		if (keys.keyboard === key) act(name);
	}
});

gamepad.buttonDown.Connect((key, processed) => {
	if (processed) return;
	for (const [name, keys] of pairs(KEYS)) {
		if (keys.gamepad === key) act(name);
	}
});

const labels = new Map<Name, TextLabel>();

for (const [name] of pairs(KEYS)) {
	const label = new Instance("TextLabel");
	label.Size = new UDim2(1, 0, 0, 30);
	label.BackgroundTransparency = 1;
	label.Parent = hints;
	labels.set(name, label);

	const button = new Instance("TextButton");
	button.Text = name;
	button.Size = new UDim2(0, 90, 0, 90);
	button.Parent = buttons;
	button.Activated.Connect(() => act(name));
}

prefer.observePreferredInput((preferred) => {
	hints.Visible = preferred !== Clack.InputType.Touch;
	buttons.Visible = preferred === Clack.InputType.Touch;
	for (const [name, label] of labels) {
		const keys = KEYS[name];
		label.Text = preferred === Clack.InputType.Gamepad ? keys.gamepad.Name : keys.keyboard.Name;
	}
});

export const showing = () => open; // bench
export const hint = () => labels.get("Swing")!.Text; // bench
