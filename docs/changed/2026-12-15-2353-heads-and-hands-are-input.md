# Heads and hands are input

A headset's head and hands were read and sent by hand, and the server trusted them. Now they are a control like any other, checked to be within reach. [Heads and hands, for VR](../guides/input.md#heads-and-hands-for-vr)

```luau,before
RunService.RenderStepped:Connect(function()
	handMoved:FireServer(VRService:GetUserCFrame(Enum.UserCFrame.RightHand))
end)
```

```rivet,new
input struct Body {
    @track(.RightHand)
    @reach(4)
    right: CFrame

    @keys(.MouseLeftButton, .ButtonR2, vr: .ButtonR1, touch: "Grab")
    grab: bool
}

on Body.grab.Pressed |player| {
    print(Body.of(player).right.Position)
}
```
