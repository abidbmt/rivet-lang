# `as?` asks an `any` what it holds

A save from an older game may be a number or a table. Asking gives the type, or `nil`.

```rivet,before
let coins: int = saved ?? 0   -- a table saved by a newer game reads as a number
```

```rivet,new
fn coins_in(saved: any) -> int {
    if let old = saved as? int {
        return old
    }

    let fields = saved as? [string: any] ?? return 0
    fields["coins"] as? int ?? 0
}

print("{coins_in(40)} {coins_in(nil)}")
```
