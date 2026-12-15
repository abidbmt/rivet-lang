# Many things at once

Bullets, motes, sparks, enemies: things a game makes by the thousand each second and throws away. As one Luau table each, they are slow to walk and leave garbage the collector must sweep, so fast Luau keeps one list per field, by hand, with a free list for the gaps. That is what an `entity struct` writes for you.

```rivet
entity struct Spark {
    at: Vector3
    speed: Vector3 = Vector3(0, 10, 0)
    age: number = 0
}
```

Each field is one column, so a hundred thousand sparks are three tables, and a spark keeps its place while it lives: nothing new for the collector each frame.

## Adding, walking and removing

```rivet
on RunService.Heartbeat |dt| {
    Spark.add(at: Vector3(0, 5, 0))

    for spark in Spark {
        spark.age += dt

        if spark.age > 3 {
            Spark.remove(spark)
            continue
        }

        spark.at += spark.speed * dt
    }
}
```

`Spark.add(...)` gives a handle, a whole number never used again, with the fields given and the defaults. `Spark.remove(x)` takes one out, and does nothing for one already out. `for x in Spark` goes over every one, in no set order: one removed is skipped, and one added during the loop may take a removed one's place and be visited. A loop over them can't wait.

`Spark.has(x)` asks whether one is still there, and `Spark.len()` counts them. Reading or setting a field of one removed stops, naming the line, rather than reading another spark's value.

```rivet
let first = Spark.add(at: Vector3(0, 0, 0))
print("{Spark.len()} sparks, the first still here: {Spark.has(first)}")
```

## Where they live

On the server, or on each client with `client entity struct`. They can't be saved or sent through a remote: send what they hold.

```rivet
client entity struct Glow {
    life: number = 1
}

client {
    let glow = Glow.add()
    glow.life -= 0.5
}
```

## How fast

The 50,000-enemy step, `bench/wave-step`, and 50,000 motes coming and going, `bench/mote-step`, are measured against careful hand-written Luau doing the same work; [bench/targets](../../bench/targets/README.md) has the targets and the results.

## Where it is in the reference

[language.md, Entities](../../language.md#entities).
