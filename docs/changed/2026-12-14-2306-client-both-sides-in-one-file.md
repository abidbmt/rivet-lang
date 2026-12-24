# `client { }`: both sides in one file

What runs on a player's computer sits beside what runs on the server, and using one side's names on the other is an error. [Server and client](../tour/12-server-client.md)

```luau,before
-- StarterPlayerScripts/Welcome.client.luau
print(`Welcome, {game:GetService("Players").LocalPlayer.Name}`)
```

```rivet,new
client {
    print("Welcome, {Players.LocalPlayer!.Name}")
}
```
