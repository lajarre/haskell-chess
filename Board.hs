{-# LANGUAGE DataKinds #-}
module Board where
  import qualified Data.Vector.Sized as V
  import Data.Finite (Finite, packFinite, getFinite)
  import Data.List as L
  import Datatypes
  import Data.Char


  next :: Color -> Color
  next White = Black
  next Black = White

  writeBoard :: Board -> String
  writeBoard board = (L.intercalate "\n" $ V.toList $ V.map (V.toList . V.map (L.head . show)) board) L.++ "\n"

  boardLineToAscii :: Int -> V.Vector Size Square -> String
  boardLineToAscii nb line = (show nb) L.++ " ║" L.++ (unwords (L.map squareToAscii (V.toList line))) L.++ "║ "  L.++ (show nb)

  boardToAscii :: Board -> String
  boardToAscii board = unlines ([
    "   A B C D E F G H   ",
    "  ╔═══════════════╗  "] L.++
    (V.toList (V.imap (\lineNb line -> boardLineToAscii (8 - fromInteger (getFinite lineNb)) line) board)) L.++
    ["  ╚═══════════════╝  ",
    "   A B C D E F G H   "
    ])

  matrixToLists :: V.Vector Size (V.Vector Size a) -> [[a]]
  matrixToLists = V.toList . V.map V.toList

  imapBoard :: (Coords -> Square -> a) -> Board -> V.Vector Size (V.Vector Size a)
  imapBoard fn board = V.imap (\lineNb line -> V.imap (\colNb square -> fn (lineNb, colNb) square) line) board

  reduceBoard :: (Coords -> Square -> a) -> (a -> a -> a) -> a -> Board -> a
  reduceBoard mapFn reduceFn accumulator board =
    let mappedBoard = imapBoard mapFn board in
      V.foldl (\acc line -> V.foldl reduceFn acc line) accumulator mappedBoard

  -- Indexing is now total: a Finite Size index can never leave the board.
  getSquare :: Board -> Coords -> Square
  getSquare board (x, y) = V.index (V.index board y) x

  -- Add an (integer) offset to a coordinate, or Nothing if it leaves the board.
  -- This replaces the old scattered `isInBoard` checks: off-board is simply
  -- not constructible.
  shift :: Coords -> (Integer, Integer) -> Maybe Coords
  shift (x, y) (dx, dy) =
    (,) <$> packFinite (getFinite x + dx) <*> packFinite (getFinite y + dy)

  isKing :: Square -> Bool
  isKing (Piece (piecetype, _)) = piecetype == King
  isKing Empty = False

  getColor :: Square -> Maybe Color
  getColor (Piece (_, color)) = Just color
  getColor Empty = Nothing

  gameOverWinner :: Board -> Maybe Color
  gameOverWinner board =
    let kings = L.concatMap (L.filter isKing . V.toList) (V.toList board)
    in if L.length kings == 2 then Nothing else getColor (L.head kings)

  -- Parsing is the boundary where the 8x8 shape must be checked; a malformed
  -- board yields Nothing instead of a silently wrong-sized Board.
  readBoard :: String -> Maybe Board
  readBoard boardString =
    traverse V.fromList (L.map (L.map (read . (:[]))) (lines boardString)) >>= V.fromList

  boardMove :: Board -> Move -> Board
  boardMove board move = V.imap (\y line ->
    V.imap (\x square -> replaceSquare board move square (x, y)) line) board

  makeMove :: GameState -> Move -> GameState
  makeMove (board, color) move = (boardMove board move, next color)

  replaceSquare ::  Board -> Move -> Square -> Coords -> Square
  replaceSquare board (origin, destination) square coords
    | coords == origin = Empty
    | coords == destination = getSquare board origin
    | otherwise = square
