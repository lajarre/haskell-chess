# haskell-chess

A small terminal chess game in Haskell (originally 2017), revived on a modern
toolchain. Human vs human or human vs a minimax AI. The board renders with
Unicode pieces; games can be saved and loaded.

This fork is also a learning vehicle: incrementally strengthening the code's
guarantees with **dependent-types techniques** (type-level board geometry,
total indexing, and eventually move legality). See `doc/dependent-types.md`.

## build & run

Requires GHC (tested on 9.14) and cabal.

```sh
cabal run haskell-chess
```

Run from the repository root so the program can find `data/board.txt`.

> On macOS with the Homebrew GHC, FFI-using dependencies need `ffi.h`, which
> lives in the SDK under an `ffi/` subdir. The committed `.mise.toml` puts it on
> `CPATH` automatically (via `mise`); without mise, build with
> `CPATH="$(xcrun --show-sdk-path)/usr/include/ffi" cabal build`.

## how to play

- Pick *start a new game* (`s`) or *load* (`l`), then choose each side as
  Human (`h`) or AI (`i`).
- Enter moves as `from``to`, e.g. `d2d4`, `e7e5`.
- Commands (prefixed with `:`):
  - `:quit` — leave the game
  - `:save <name>` — save the current game to `games/<name>.chess`

The AI plays automatically on its turn (minimax, material + mobility
heuristic).

## layout

| file           | role                                           |
| -------------- | ---------------------------------------------- |
| `Main.hs`      | IO loop, input parsing, save/load              |
| `Datatypes.hs` | core types (pieces, squares, board, coords)    |
| `Board.hs`     | board rendering, indexing, applying moves      |
| `Rules.hs`     | move generation per piece                      |
| `AI.hs`        | minimax search and board heuristic             |
