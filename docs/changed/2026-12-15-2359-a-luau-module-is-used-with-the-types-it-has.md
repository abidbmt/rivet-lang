# A Luau module is used with the types it has

What a module of yours gives was written a second time in Rivet, and the copy drifted. Its own `export type`s say it. [Packages and Luau](../guides/packages.md#luau-already-in-the-place)

```rivet,before
use "@game/ServerScriptService/Shop" as shop {
    fn price(item: string) -> int
}
```

```rivet,piece
use "@game/ServerScriptService/Shop" as shop

print(shop.price("Sword"))
```
