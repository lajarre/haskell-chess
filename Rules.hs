{-# LANGUAGE DataKinds #-}
module Rules where
  import Datatypes
  import Data.List as L
  import qualified Data.Vector.Sized as V
  import Data.Finite (getFinite)
  import Data.Maybe (mapMaybe)
  import Data.Char
  import Board

  chessCoords :: Coords -> String
  chessCoords (x, y) = [Data.Char.chr (fromInteger (getFinite x) + 65)] L.++ (show (8 - getFinite y))

  chessMove :: Move -> String
  chessMove (origin, destination) = (chessCoords origin) L.++ "->" L.++ (chessCoords destination)

  isPlayerPiece :: Color -> Square -> Bool
  isPlayerPiece _ Empty = False
  isPlayerPiece color (Piece (pieceType, pieceColor)) = pieceColor == color

  moveReturnsError :: GameState -> Move -> Maybe String
  moveReturnsError (board, color) (origin, destination)
    | not (isPlayerPiece color square) = Just $ "Not your piece: " L.++ show square
    | not (destination `L.elem` possibleDestinations) = Just $ "Impossible move from " L.++ (show square) L.++"\nPossible moves=" L.++ L.concatMap chessCoords possibleDestinations
    | otherwise = Nothing
    where
      square = getSquare board origin
      possibleDestinations = possibleDestinationsFromOrigin (board, color) origin

  -- TODO1: if king check then possible moves change
  possibleDestinationsFromOrigin :: GameState -> Coords -> [Coords]
  possibleDestinationsFromOrigin (board, color) origin =
    case getSquare board origin of
      Empty -> []
      Piece (pieceType, pieceColor) ->
        if pieceColor == color then possibleDestinationsPerType (board, color) origin pieceType pieceColor
        else []

  possibleDestinationsPerType :: GameState -> Coords -> PieceType -> Color -> [Coords]
  -- TODO4: castling
  possibleDestinationsPerType gameState origin King _ = (moveInLine gameState origin 1) L.++ (moveInDiagonal gameState origin 1)
  possibleDestinationsPerType gameState origin Queen _ = (moveInLine gameState origin 8) L.++ (moveInDiagonal gameState origin 8)
  possibleDestinationsPerType gameState origin Rook _ = moveInLine gameState origin 8
  possibleDestinationsPerType gameState origin Bishop _ = moveInDiagonal gameState origin 8
  possibleDestinationsPerType gameState origin Horse _ = moveHorse gameState origin
  possibleDestinationsPerType gameState origin Pawn White = movePawn gameState origin (-1)
  possibleDestinationsPerType gameState origin Pawn Black = movePawn gameState origin (1)

  possibleMovesFromOrigin :: Coords -> [Coords] -> [Move]
  possibleMovesFromOrigin origin [] = []
  possibleMovesFromOrigin origin (dest:rest) = ((origin, dest):(possibleMovesFromOrigin origin rest))

  getListFromCoords :: GameState -> Coords -> [Move]
  getListFromCoords gameState coords = possibleMovesFromOrigin coords (possibleDestinationsFromOrigin gameState coords)

  boardPossibleMoves :: GameState -> [Move]
  boardPossibleMoves gameState =
    let listMatrix = V.imap (\lineNb line -> V.imap (\colNb square -> getListFromCoords gameState (lineNb, colNb)) line) (fst gameState) in
      L.concat . L.concat $ matrixToLists listMatrix

  movePawn :: GameState -> Coords -> Int -> [Coords]
  movePawn gameState origin pawnDirection = (movePawnStraight gameState origin pawnDirection) L.++ (movePawnEat gameState origin pawnDirection)

  movePawnStraight :: GameState -> Coords -> Int -> [Coords]
  -- TODO2 - Write rule for end of board transformation as Queen or other
  movePawnStraight (board, color) origin@(x, y) pawnDirection =
    L.filter
      (\coords -> (getSquare board coords) == Empty)
      (mapMaybe (shift origin) deltas)
    where
      pd = fromIntegral pawnDirection :: Integer
      yi = getFinite y
      deltas = (0, pd) : (if (yi == 1 && pawnDirection == 1) || (yi == 6 && pawnDirection == -1) then [(0, 2 * pd)] else [])

  movePawnEat :: GameState -> Coords -> Int -> [Coords]
  -- TODO2 - Write rule for end of board
  -- TODO3 - Write en passant rule
  movePawnEat (board, color) origin pawnDirection =
    L.filter
      (\coords -> isPlayerPiece (next color) (getSquare board coords))
      (mapMaybe (shift origin) [(1, pd), (-1, pd)])
    where pd = fromIntegral pawnDirection :: Integer

  moveInLine :: GameState -> Coords -> Int -> [Coords]
  moveInLine gameState origin distance = L.concatMap (checkDirection gameState origin distance) [(1, 0), (-1, 0), (0, 1), (0, -1)]

  moveInDiagonal :: GameState -> Coords -> Int -> [Coords]
  moveInDiagonal gameState origin distance = L.concatMap (checkDirection gameState origin distance) [(1, 1), (1, -1), (-1, -1), (-1, 1)]

  moveHorse :: GameState -> Coords -> [Coords]
  moveHorse (board, color) origin =
    L.filter
      (\coords -> not (isPlayerPiece color (getSquare board coords)))
      (mapMaybe (shift origin) [(2, 1), (1, 2), (2, -1), (1, -2), (-2, -1), (-1, -2), (-2, 1), (-1, 2)])

  canContinueInDirection :: GameState -> Coords -> Maybe Bool
  canContinueInDirection (board, color) coords
    | isPlayerPiece color square = Nothing -- own piece: stop, exclude
    | otherwise = Just (square == Empty) -- Empty: keep scanning, opponent piece: stop but keep move as possible
    where
      square = getSquare board coords

  -- Scan a ray from origin along unit direction (dx, dy), up to `distance`
  -- steps. shift drops off-board squares, so the ray naturally ends at the edge.
  checkDirection :: GameState -> Coords -> Int -> (Integer, Integer) -> [Coords]
  checkDirection gameState origin distance (dx, dy) = L.foldr step [] ray
    where
      ray = mapMaybe (\k -> shift origin (k * dx, k * dy)) [1 .. fromIntegral distance]
      step coords ys =
        case canContinueInDirection gameState coords of
          Nothing -> []
          Just False -> [coords]
          Just True -> (coords : ys)
