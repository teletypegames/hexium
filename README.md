# Hexium

A hexagonal infection board game for the Commodore 64: clone into the next cell or jump two, turn every neighbouring enemy piece to your colour, and own the board against the computer or a friend.

A Commodore 64 game, built and published by WarpEngine: every push to the default branch builds it,
a version tag releases it.

## How it plays

- Two sides take turns on a board of hexagonal cells.
- A move takes one of your pieces to an empty cell: next door it **clones** (the old piece stays), two cells away it **jumps** (the old cell empties).
- Every enemy piece next to the cell you land on turns to your colour.
- A side that cannot move passes. The game ends when the board is full or a side has no pieces left: the side with more pieces wins.

## Build

```sh
make build   # acme -f cbm -o hexium.prg main.asm
make run     # in VICE (x64sc)
```

Or open the folder in the dev container (`.devcontainer/`): it has the same toolchain as the pipeline.

## Licence

MIT, see [LICENSE](LICENSE).
