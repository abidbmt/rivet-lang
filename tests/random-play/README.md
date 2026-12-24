# Games with faults for random play

Games with faults their own tests don't find: `rivet test --random` plays them, finds each fault, the same way every time by the play's number, and cuts it down to a test. `cargo test --test random_play`.
