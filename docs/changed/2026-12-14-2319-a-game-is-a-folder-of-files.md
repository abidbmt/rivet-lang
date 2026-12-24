# A game is a folder of files

`require` needs a path and an order. `use` names the file, and `pub` says what others may use. [Files and packages](../tour/13-files.md)

```luau,before
local Hero = require(script.Parent.Hero)
print(Hero.price(3))
```

```rivet,piece
-- hero.rivet
pub fn price(level: int) -> int {
    level * 10
}

-- main.rivet
use hero.{price}

print(price(3))
```
