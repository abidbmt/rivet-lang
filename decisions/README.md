# Decisions

The choices about Rivet that had really two ways and that later work must follow, one entry each. Claude makes them; the owner changes any of them at any time. When a choice is replaced, its old text goes. Entries to 2026-12-15 are in [../decisions.md](../decisions.md); every one since is a file here, so two pull requests never write the same lines.

A file is named by the UTC date and time it was written and a few words of its title, `2026-12-15-0421-one-file-per-decision.md`, so name order is the order they were made. It holds one entry, as decisions.md's do:

```
2026-12-15  One title line, after the date and two spaces
  before:  the code before
  after:   the code after
  why:     why, in three lines at most
  undo:    how hard it is to undo
```

`cargo test` checks the names and the shape (`compiler/tests/decisions.rs`). Read them all in order with `cat decisions.md decisions/2*.md`.
