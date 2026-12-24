# `is` asks which case, and `if let` takes what it holds

Asking whether a man is down took a `match` of three lines when `Down` holds a time, and a `let` above the `if` it was for. Now `is` asks for the case, whatever it holds, `is not` the opposite, and `==` asks for the whole value. `if let` takes what one case holds, with `else if let` for the next. An enum whose cases hold nothing is compared with `==` as before. [Asking for one case](../tour/06-enums.md#asking-for-one-case)

```rivet,before
enum Doing {
    Up
    Down(ends: number)
}

struct Man {
    doing: Doing = .Up
}

fn step(man: Man, now: number) {
    let is_down = match man.doing {
        Down(_) => true
        _ => false
    }

    if not is_down {
        print("walks on")
    }

    match man.doing {
        Down(ends) => {
            if now > ends {
                man.doing = .Up
            }
        }
        _ => {}
    }
}
```

```rivet,new
enum Doing {
    Up
    Down(ends: number)
}

struct Man {
    doing: Doing = .Up
}

fn step(man: Man, now: number) {
    if man.doing is not .Down {
        print("walks on")
    }

    if let Down(ends) = man.doing {
        if now > ends {
            man.doing = .Up
        }
    }
}
```
