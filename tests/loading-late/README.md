# A later file's `load`

`first.rivet` waits for the first picture in its `client` block and so holds up `main.rivet`, whose `load` must still be waited for. `cargo test --test loading`.
