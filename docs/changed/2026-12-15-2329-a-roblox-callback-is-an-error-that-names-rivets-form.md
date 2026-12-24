# A Roblox callback is an error that names Rivet's form

`OnServerInvoke`, `ProcessReceipt` and the like each have a form in Rivet that checks more. The error writes it.

```rivet,before
remote.OnServerInvoke = buy
```

```rivet,new
server remote fn buy(player: Player, item: string) -> bool {
    print("{player.Name} wants {item}")
    item == "Sword"
}
```
