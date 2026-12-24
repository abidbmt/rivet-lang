# `asset struct`: animations and sounds by name

An id copied wherever it plays, loaded onto each character by hand. [Animations and sounds](../guides/assets.md)

```luau,before
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://522635514"
local track = body.Humanoid.Animator:LoadAnimation(animation)
track:Play()
```

```rivet,new
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation
}

on Players.spawned |_, character| {
    Axe.of(character).chop.Play()
}
```
