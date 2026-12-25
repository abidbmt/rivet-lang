# A screen that is switched off waits

What follows the clock on a `ScreenGui` that is off isn't worked out, and is right in the picture that shows it: each test here is a way in which somebody could still see an old value. `raw`, a Luau package, reads a thing as it is, which no line of Rivet can. `cargo test --test hidden` plays them at both levels and on a bad network.

The runtime's part is [hidden.rs](../../compiler/src/runtime/hidden.rs), and what may wait at all is found in [luau/hidden.rs](../../compiler/src/luau/hidden.rs). [cases/screens-off.rivet](../cases/screens-off.rivet) shows the Luau, and a story that draws a window nobody switched on.
