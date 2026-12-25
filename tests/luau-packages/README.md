# Luau packages on the stand-in server

`tools`, a Luau package, needs one of Roblox's globals in each of its functions: `task`, `os`, `Vector3`, `Instance`, `game`. The tests call it on the server and on two players' sides, each with a `game` of its own, and the story shows a label it makes. `cargo test --test luau_packages` plays them at both levels and on a bad network.

How a package's files get their globals is `side_packages` in [standin.rs](../../compiler/src/standin.rs).
