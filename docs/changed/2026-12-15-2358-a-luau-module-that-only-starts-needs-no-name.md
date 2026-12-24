# A Luau module that only starts needs no name

A Luau game starts its server with a script that requires each module. In Rivet each is one line.

```luau,before
require(ServerScriptService.RoundHandler)
```

```rivet,piece
use "@game/ServerScriptService/RoundHandler"
```
