# A case named among a case's values matches that case

`Err(TooPoor)` made a new name that took every error, so each one printed "too poor".

```rivet,before
match buy(25) {
    Ok(left) => print("left: {left}")
    Err(TooPoor) => print("too poor")   -- ran for every error
    Err(SoldOut) => print("sold out")
}
```

```rivet,new
enum No {
    TooPoor
    SoldOut
}

fn buy(coins: int) -> Result[int, No] {
    if coins < 10 { Err(.TooPoor) } else { Err(.SoldOut) }
}

match buy(25) {
    Ok(left) => print("left: {left}")
    Err(TooPoor) => print("too poor")
    Err(SoldOut) => print("sold out")
}
```
