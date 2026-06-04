{-# LANGUAGE DataKinds #-}
module Datatypes where
  import qualified Data.Vector.Sized as V
  import Data.Finite (Finite)
  import Data.List
  import Data.Char

  data Player = Human | IA deriving (Eq)
  type PlayerCouple = (Player, Player)
  data PieceType = Pawn | King | Queen | Rook | Bishop | Horse deriving (Show, Eq)
  data Color = Black | White deriving (Eq, Show)
  type PieceInfo = (PieceType, Color)

  type Size   = 8
  type File   = Finite Size   -- column (x), 0..7
  type Rank   = Finite Size   -- row (y), 0..7
  type Coords = (File, Rank)
  type Move   = (Coords, Coords)

  data Square = Empty | Piece PieceInfo deriving (Eq)

  instance Show Square where
    show Empty = "."
    show (Piece (pieceType, White)) = [Data.List.head (show pieceType)]
    show (Piece (pieceType, Black)) = [toLower $ Data.List.head (show pieceType)]

  type Board = V.Vector Size (V.Vector Size Square)
  type GameState = (Board, Color)

  instance Read Square where
    readsPrec d ('k': therest) = [(Piece (King, Black), therest)]
    readsPrec d ('q': therest) = [(Piece (Queen, Black), therest)]
    readsPrec d ('r': therest) = [(Piece (Rook, Black), therest)]
    readsPrec d ('b': therest) = [(Piece (Bishop, Black), therest)]
    readsPrec d ('h': therest) = [(Piece (Horse, Black), therest)]
    readsPrec d ('p': therest) = [(Piece (Pawn, Black), therest)]
    readsPrec d ('K': therest) = [(Piece (King, White), therest)]
    readsPrec d ('Q': therest) = [(Piece (Queen, White), therest)]
    readsPrec d ('R': therest) = [(Piece (Rook, White), therest)]
    readsPrec d ('B': therest) = [(Piece (Bishop, White), therest)]
    readsPrec d ('H': therest) = [(Piece (Horse, White), therest)]
    readsPrec d ('P': therest) = [(Piece (Pawn, White), therest)]
    readsPrec d ('.': therest) = [(Empty, therest)]
    readsPrec d _ = []

  squareToAscii :: Square -> String
  squareToAscii Empty = "."
  squareToAscii (Piece (King, Black)) = "♚"
  squareToAscii (Piece (Queen, Black)) = "♛"
  squareToAscii (Piece (Rook, Black)) = "♜"
  squareToAscii (Piece (Bishop, Black)) = "♝"
  squareToAscii (Piece (Horse, Black)) = "♞"
  squareToAscii (Piece (Pawn, Black)) = "♟"
  squareToAscii (Piece (King, White)) = "♔"
  squareToAscii (Piece (Queen, White)) = "♕"
  squareToAscii (Piece (Rook, White)) = "♖"
  squareToAscii (Piece (Bishop, White)) = "♗"
  squareToAscii (Piece (Horse, White)) = "♘"
  squareToAscii (Piece (Pawn, White)) = "♙"


