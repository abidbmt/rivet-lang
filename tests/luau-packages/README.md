# Luau packages on the stand-in server

`tools`, a Luau package, needs one of Roblox's globals in each of its functions: `task`, `os`, `Vector3`, `Instance`, `game`, and finds its parts by its `script`. The tests call it on the server and on two players' sides, each with a `game` of its own, and the story shows a label it makes. Three tests name nothing of Roblox's: only the package does, which sends them to the stand-in server. `cargo test --test luau_packages` plays them at both levels and on a bad network.

How a package's files get their globals is `side_packages` in [standin.rs](../../compiler/src/standin.rs), and what a package asks of Roblox is found in [needs.rs](../../compiler/src/packages/needs.rs).
