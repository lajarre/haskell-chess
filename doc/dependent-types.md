# dependent types in haskell-chess

A log of how we use type-level techniques to push runtime invariants into the
types, so that whole classes of bugs stop being expressible. "Dependent types"
here means the practical Haskell flavour: `DataKinds`, `GADTs`, type-level
`Nat`s, sized vectors, and finite index types — not full Π-types.

## why this codebase

The 2017 baseline leans on loosely-typed, partial operations:

- `type Coords = (Int, Int)` — any pair of `Int`s is a "coordinate", including
  off-board ones like `(-1, 99)`.
- `getSquare board (x, y) = board ! y ! x` — partial; an off-board coordinate
  crashes at runtime.
- `isInBoard :: Coords -> Bool` is threaded through every move generator to
  paper over the above.
- `type Board = Vector (Vector Square)` — nothing guarantees it is 8×8.

Each of these is an invariant the programmer *knows* but the compiler does not.

## wave 1 — board geometry

Goal: make off-board coordinates **unrepresentable** and indexing **total**.

Tools:

- [`finite-typelits`](https://hackage.haskell.org/package/finite-typelits):
  `Finite n` is an integer known to be in `[0, n)`. `packFinite :: Integer ->
  Maybe (Finite n)` is the only way in from a raw number, so bounds are checked
  exactly once, at the boundary.
- [`vector-sized`](https://hackage.haskell.org/package/vector-sized):
  `Vector n a` carries its length `n` in the type. Indexing with `Finite n` is
  **total** — no `Maybe`, no crash.

New core types:

```haskell
type Size   = 8
type File   = Finite Size          -- column, 0..7
type Rank   = Finite Size          -- row,    0..7
type Coords = (File, Rank)
type Board  = Vector Size (Vector Size Square)
```

Consequences:

- `getSquare :: Board -> Coords -> Square` becomes total. The `!` partiality is
  gone.
- `isInBoard` disappears. Movement that would leave the board is expressed by
  `shift :: Coords -> (Integer, Integer) -> Maybe Coords` (built on
  `packFinite`); an off-board destination is simply `Nothing`, filtered out with
  `mapMaybe`.
- The board is 8×8 *by construction*. The cost is paid once, at the parsing
  boundary (`Vector.fromList :: [a] -> Maybe (Vector n a)`), where malformed
  input must now be handled explicitly instead of silently producing a
  wrong-sized board.

The lesson: a dependent index (`Finite Size`) tied to a sized container
(`Vector Size`) turns a scattered runtime check (`isInBoard` everywhere) into a
single boundary check, and makes the happy path total.

## roadmap

- **wave 2 — turn/colour in the type.** Track whose move it is at the type
  level (e.g. an indexed game state) so that applying a move for the wrong side
  cannot typecheck.
- **wave 3 — move legality.** Encode per-piece movement so that constructing an
  illegal move is a type error, not a runtime `Maybe`. The deep end; builds on
  waves 1–2.
