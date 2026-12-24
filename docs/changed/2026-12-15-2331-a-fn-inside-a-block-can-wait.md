# A `fn` inside a block can wait

A helper written inside a block couldn't wait, though it was only ever called by its name.

```rivet,before
client {
    fn greet() {
        await task.wait(1)   -- error: a function value can't wait
        print("hello")
    }
}
```

```rivet,new
client {
    fn greet() {
        await task.wait(1)
        print("hello")
    }

    await greet()
}
```
