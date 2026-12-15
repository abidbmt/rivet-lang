# Port: Welcome To Hell's activation

[Welcome To Hell's proof of concept](https://github.com/welcomestohell/wth-poc) at `58ad4779ea` (zlib, Team Fireworks, 2025, [original/LICENSE.md](original/LICENSE.md)), the engine of a tower game kept open as an archive. [original/](original/) holds `kit/std/activation.luau`, how a tower's parts switch on (by a touch, a prompt, a click or a key), with what it calls: `touch.luau`, `character.luau`, `attributes/`, and the two packages it names, `@rbxts/trove` 1.3.0 (MIT) and `@rbxts/t` 3.2.1 (ISC), all unchanged ([original/SOURCE.md](original/SOURCE.md)). It runs on each player's client. As the zlib license asks: the Rivet files are altered versions, not the original.

**Result, 2026-12-14.** The port prints the original's play at every level, with the same connections held at each point, but for one line and one order. The line is the original's one real bug, which Rivet refuses to compile: the port writes what the line means, so KeyPad switches on when E is pressed, and prints five lines more. The order is what ends first when a part is switched off: the port prints two lines more ([port.out](port.out), below). It is 146 lines of code against the original's 174, which also takes its Attribute class (49) and the Trove and t packages; the game's side is 22 against 26.

| File | What it is |
|---|---|
| [activation.rivet](activation.rivet), [touch.rivet](touch.rivet), [character.rivet](character.rivet) | The port: `activation.luau`, and what it uses of `touch.luau` and `character.luau` |
| [button.rivet](button.rivet), [main.rivet](main.rivet) | The game's side, as [button.luau](button.luau) is for the original: a part pressed as the kit's Button script presses one (`kit/scripts/Core/Gameplay/Button`), its sound, tween and glow left out, for every part tagged `Button` |
| [roblox.luau](roblox.luau) | The stand-in world: Instances and enum items as userdata, signals run at once, a clock, a local player with a character, input, and a tower of 14 parts, one for each way of switching on and each corner |
| [play.luau](play.luau) | Nine seconds of play: touches by the player's foot and by a brick, prompts triggered by the player and by another, clicks, keys, a part switched on late, a part destroyed while pressed |
| [drive.luau](drive.luau), [stand-in.luau](stand-in.luau) | The original's run, each file inside a function `require` finds by its path, and the port's (its client's part), put together by `compiler/tests/ports.rs` |
| [expected.out](expected.out), [port.out](port.out) | What the original prints, and what the port prints |

`world.live()` counts the connections held to the world's events, so a leak shows in both alike. It leaves out `Destroying`, which each side uses its own way to tie what it holds to a part's life: the original a Trove's connection, the port Rivet's `until`. The original held 21 at the start, 20 at 5 s, 19 once PromptPad was destroyed and 20 at the end; the port the same.

## The bug: `InputObject == Enum.KeyCode`

```luau
-- original/activation.luau:166
if not gameProcessed and inputObject == activation.ActivationKeyCode(instance) then
```

An `InputObject` is never equal to an `Enum.KeyCode`, so pressing E never switches KeyPad on. Rivet refuses the line:

```text
activation.rivet:121:38: error: InputObject and Enum.KeyCode? are never equal
```

The port writes what the line means, `input.KeyCode == activation_key_code(instance)`. So at 2 s the unprocessed E presses KeyPad, and at 4 s KeyPad is let go:

```diff
   (key Enum.KeyCode.E, processed false)
+  Workspace.Tower.KeyPad.Activatable = false
+  Workspace.Tower.KeyPad.ButtonPressed = true
+  pressed KeyPad
   (key Enum.KeyCode.Q, processed false)
 ...
   Workspace.Tower.ClickKept.Activatable = true
   Workspace.Tower.ClickKept.ActivationClickDetector.MaxActivationDistance = 20
+  Workspace.Tower.KeyPad.ButtonPressed = false
+  Workspace.Tower.KeyPad.Activatable = true
```

The old Rivet compiled the line without a word (the old port, 2026-12-13); this one has refused `==` between two types that are never equal since then.

## The order: last tied, first ended

A part's handlers end with a `Lifetime`, which ends what is tied to it last tied first, as Fusion's scopes and Rivet's `defer` do. `@rbxts/trove` 1.3.0 ends in the order added. So when PromptPad is pressed, the original destroys its prompt and then switches it off, which the world doesn't print for a prompt no longer in it; the port switches it off, then destroys it:

```diff
   Workspace.Tower.PromptPad.Activatable = false
+  Workspace.Tower.PromptPad.ActivationProximityPrompt.Enabled = false
   - Workspace.Tower.PromptPad.ActivationProximityPrompt
```

It happens twice, and on Roblox the two orders leave the same place: no prompt.

## Where Rivet hurt

- **Fixed here: a handler ended only with an Instance.** `until` took an Instance, so each time a part was switched on, its handlers ended with a Folder made for that and never parented, destroyed when the part was switched off or destroyed. Now a `Lifetime` ends them when code says so, and with the part (decisions.md, 2026-12-14):

  ```luau
  -- original
  local activationTrove = trove:extend()
  ...
  trove:add(activation.Activatable:changed(instance, function(new)
  	activationTrove = activationTrove:clean()
  	activationTrove = trove:extend()
  ```

  ```rivet
  -- the port before
  var scope = Folder(Name: "Activation")
  ...
  on instance.GetAttributeChangedSignal("Activatable") until instance {
      scope.Destroy()
      scope = Folder(Name: "Activation")
  ...
  on instance.Destroying {
      scope.Destroy()
  }
  ```

  ```rivet
  -- the port now
  var activation = Lifetime(within: instance)
  ...
  on instance.GetAttributeChangedSignal("Activatable") until instance {
      activation.end()
      activation = Lifetime(within: instance)
  ```

  An Instance a Trove would destroy is made `until life`, `ClickDetector(..., Parent: parent) until life`; what it would undo is `on life.ended`.
- **Attributes are named at each read.** The original declares each once, `Attribute("Activatable", t.boolean, false)`, then reads `Activatable(instance)`. The port writes a function per attribute, `instance.GetAttribute("Activatable") as? bool ?? false`, and names it again in `GetAttributeChangedSignal("Activatable")`. A `tag struct` declares attributes once, but needs a tag, and only the server changes its fields: the kit sets `Activatable` on a client.
- **Fixed here:** `as? Enum.KeyCode` from an attribute, which `as?` refused, and `on x.GetAttributeChangedSignal(...)`, which wasn't an event Rivet knew (decisions.md, 2026-12-14).

Two places where the port does a little more than the original, since Rivet's types say so:

- `player.Character` is a `Character`, so a model without a `Humanoid` and a `HumanoidRootPart` is no character; the original takes any model. The world's character has both.
- A child named `ActivationClickDetector` that is a `DragDetector` (a kind of ClickDetector) is kept by `as? ClickDetector`; the original's `ClassName ~= "ClickDetector"` calls it a fake. The play has none.

## Where it helped

- **The original's bug is a compile error.** It is the line that matters most in the file.
- **A press is `spawn until button` with a `defer`.** The original's `trove:extend()`, `trove:add(function ... end)` and `task.delay` become one block, whose `defer` runs after 2 s or when the part is destroyed, whichever comes first:

  ```rivet
  spawn until button {
      defer {
          button.SetAttribute("ButtonPressed", false)
          button.SetAttribute("Activatable", true)
      }
      await task.wait(DURATION)
  }
  ```
- **No growing Trove.** The original's `activationTrove = activationTrove:clean()` leaves each cleaned trove in its parent's list, so a part switched off and on 5,000 times holds 5,000 empty troves. The port's lifetime holds one `Destroying` connection of its own, let go when it ends, so nothing is left of it.
- **The behaviours are one `match`** on the attribute's text, where the original keeps a frozen table of records, each with an optional `predicate` and an `implement` function. An Instance is made with its properties, `ProximityPrompt(Name: ..., Parent: parent)`.

The old port (`carried/ports/wth-activation`, 2026-12-13) listed 12 places in activation where Rivet hurt. Since then Rivet has built a function's type, an Instance made typed with its properties, a text, a bool and now an enum item read from an attribute, `==` refused between types never equal, `if` with a value where it used a late `let`, and `as?` tested once; and with no Trove to write, its pool, its keys and its walk are gone. Attributes named at each read is still there; the handler that ended only with an Instance was new, and is fixed. The networking read of Blink's Luau stays in `carried/ports/wth-activation/net/`.

Not timed in this Rivet, and not run in Roblox Studio.
