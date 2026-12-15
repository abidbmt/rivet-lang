2026-12-15  Every check runs in the thread's own container; GitHub Actions only by hand
  before:  on: pull_request and push to main
           -- tests, grammar, editor, two Neovim jobs, and release on Linux,
           -- Windows and macOS: about 84 billed minutes each push and each
           -- merge (9 Linux, 7 more for release, 9 Windows x 2, 5 macOS x 10)
  after:   sh tools/check.sh   -- main merged in, then every check, here
           on: workflow_dispatch   -- tests and release, by hand only
  why:     the owner, 2026-12-15: 90% of the month's Actions minutes were gone, and the project must not stop when they run out. Each thread already has a machine with Rust, Luau and bison, and already ran cargo test before merging; the script runs what CI ran (format, lint, cargo test, every example's tests and places, the editors' own tests when they change), on the branch merged with main. Releases for Windows and macOS are the one thing a Linux container can't check; they wait for the CI alternative the owner asked for.
  undo:    easy: put `pull_request` back in the workflows' `on:`
