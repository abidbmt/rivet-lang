2026-12-15  `rivet convert` checks a Luau `::` cast once, writes a list of connections as a `Lifetime`, and drops a test that never changes
  before:  kept place/StarterPlayer/StarterPlayerScripts/Modules/ClientCoinAnimator.luau as Luau:
           client_coin_animator.rivet:53: expected BasePart, and this is BasePart?

           -- the Rivet it could not finish
           pub client fn on_coin_removed(coin: BasePart?) {
               if let data = active_coins[coin] {
                   if true {
                       data.part.Destroy()
                   }
                   active_coins.remove(coin)
               }
           }

           pub client fn client_coin_animator_init() -> [Lifetime] {
               let connections: [Lifetime] = []
               connections.push(RunService.RenderStepped.Connect(on_render_stepped))
               connections.push(CollectionService.GetInstanceAddedSignal("AnimatedCoin").Connect(|instance: any| {
                   on_coin_added(instance as? BasePart)
               }))
               connections
           }
  after:   pub client fn on_coin_removed(coin: BasePart) {
               if let data = active_coins[coin] {
                   data.part.Destroy()
                   active_coins.remove(coin)
               }
           }

           pub client fn client_coin_animator_init() -> Lifetime {
               if is_initialized {
                   return Lifetime()
               }

               is_initialized = true

               let connections = Lifetime()

               on RunService.RenderStepped until connections |delta_time| {
                   on_render_stepped(delta_time)
               }

               on CollectionService.GetInstanceAddedSignal("AnimatedCoin") until connections |instance| {
                   on_coin_added(instance as? BasePart ?? return)
               }

               for instance in CollectionService.GetTagged("AnimatedCoin") {
                   on_coin_added(instance as? BasePart ?? continue)
               }

               connections
           }

           -- 0 of 13 files kept as Luau
  why:     the brief "The last file `rivet convert` keeps as Luau". Luau's `x :: C` says `x` is a `C`; the converter
           typed it `C?`, so the function it went to took `BasePart?` and every use failed to check. Now a cast is a
           `C` and is checked where it is: `as? C ?? return` in a function that gives back nothing (a handler's
           `return` skips that call, as the module's own `if not coin:IsA("BasePart") then return end` did), `??
           continue` in a loop's pass, and `(x as? C)!`, a stop naming the line, where neither can leave (a file's
           top level, a function that gives back a value). The other way was a stop everywhere, `(x as? C)!`, which
           catches a wrong cast as loudly as Luau's own later error would; it turns a tagged Model, which this
           module skips by design, into a stop each time it is tagged, so the check that leaves is the default and
           the stop is kept for where nothing can leave. Only a wrong cast acts differently from Luau, which goes
           on with the wrong value. A `local conns = {}` whose every use is `table.insert(conns, event:Connect(f))`,
           `return conns` or a loop of `c:Disconnect()` is a `Lifetime` (convert/connections.rs): `on event until
           conns`, `conns.end()`, a `return {}` beside it `Lifetime()`, and a caller's loop over what it gave back
           `.end()` too. For `on` to take the tag signals, tools/roblox-api.py types `GetInstanceAddedSignal` and
           `GetInstanceRemovedSignal` as `event(Instance)`: the docs (creator-docs f1ece7cb) give them as
           `RBXScriptSignal`, and their sample "Deadly Bricks using CollectionService" connects
           `onInstanceAdded(object)` and `onInstanceRemoved(object)`, each given the Instance, as Rivet's tag structs
           already read them on Roblox. Since a tag read by hand now checks, it warns as the other Luau habits do:
           `GetTagged` and `GetInstanceAddedSignal` name a `tag struct` (`tag_by_hand`), as docs/style.md's "Tagged
           things" says. A test that never changes is dropped: `if data.part` of a field never `nil` runs its block
           as the lines around it, `if not x then return end` of a name already never `nil` goes, and so does
           `if not coin:IsA("BasePart")` of a `coin: BasePart`.
  undo:    easy: infer.rs `ExprKind::Cast` back to `opt(Ty::Class(k))`, write.rs `checked`; convert/connections.rs and
           its uses; tools/roblox-api.py's two OVERRIDES, then `python3 tools/roblox-api.py`
