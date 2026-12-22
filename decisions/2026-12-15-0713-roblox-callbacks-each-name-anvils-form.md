2026-12-15  Roblox's callbacks are errors that name Anvil's form for the job; the chat ones stay planned
  before:  remote.OnServerInvoke = process_purchase

           `OnServerInvoke` is not a property
  after:   remote.OnServerInvoke = process_purchase

           Roblox's `OnServerInvoke` is a `server remote fn` that gives back a value, which checks what the client sends
           help: `server remote fn buy(player: Player, item: string) -> bool { ... }`, called on a client as `await buy(item)`
  why:     the brief "What `anvil convert` still keeps as Luau" said Roblox's callbacks were planned. compiler/roblox/api.txt
           (API dump version-1c723b482cbb4ba4) has ten a game sets: `RemoteFunction.OnServerInvoke` and
           `OnClientInvoke`, `BindableFunction.OnInvoke`, `MarketplaceService.ProcessReceipt`,
           `IntegrityService.EvaluatePlayerDeviceTrust`, and five of chat's (`TextChannel.OnIncomingMessage` and
           `ShouldDeliverCallback`, `TextChatService.OnIncomingMessage`, `OnBubbleAdded` and `OnChatWindowAdded`).
           Four already have an Anvil form that does the job with more checked: a `server remote fn` that gives back
           a value (its values checked, its calls limited, its answer typed), `@product` (each purchase given once,
           the save written first), and a file's `pub fn` (a BindableFunction calls a function on the same side).
           `OnClientInvoke` is refused: Roblox's docs (creator-docs f1ece7cb, `InvokeClient`) say "If the client
           doesn't return a value, the server yields forever", so the server sends with a `client remote fn` and the
           client answers with a remote of its own. A form of `on` that answers was the other way,
           `answer remote.OnServerInvoke |player| { ... }`; it would give two ways to write a remote, one with
           nothing checked. The chat callbacks and device trust have no Anvil form yet and stay planned, named in
           the error.
  undo:    easy: check.rs `callback`, called where a field is read or set and where an Instance is made
