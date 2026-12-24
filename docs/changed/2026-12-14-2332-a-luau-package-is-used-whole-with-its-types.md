# A Luau package is used whole, with its types

`rivet add` puts it in the game, and a wrong call is an error. [Using a Luau package](../guides/packages.md#using-a-luau-package)

```luau,before
local Signal = require(ReplicatedStorage.Packages.Signal)
local hits = Signal.new()
```

```rivet,piece
use signal

let hits: signal.Signal[int] = signal.new()
```
