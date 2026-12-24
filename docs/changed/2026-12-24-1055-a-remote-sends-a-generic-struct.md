# A remote sends a generic struct

A generic struct or enum goes through a remote when what it holds there does. Before, a library's struct with the game's own type inside had to be sent in pieces, or written once for each type. [Remotes](../guides/remotes.md#what-a-remote-can-carry)

```rivet,before
struct SwordOffer {
    item: Sword
    price: int
}

struct PetOffer {
    item: Pet
    price: int
}

client remote fn show_offers(swords: [SwordOffer], pets: [PetOffer]) {
    print("{swords.len()} swords and {pets.len()} pets")
}
```

```rivet,new
struct Sword {
    damage: int
}

struct Pet {
    speed: number
}

struct Offer[T] {
    item: T
    price: int
}

client remote fn show_offers(swords: [Offer[Sword]], pets: [Offer[Pet]]) {
    print("{swords.len()} swords and {pets.len()} pets")
}
```
