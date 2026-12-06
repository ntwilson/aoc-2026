module Day01 (Input, inputP, part1) where

import Prelude

import Control.Alt ((<|>))
import Data.List (List)
import Data.String.CodePoints (codePointFromChar)
import Parsing (Parser)
import Parsing.Combinators (sepEndBy)
import Parsing.String (string)
import Parsing.String.Basic (takeWhile1)
import Partial.Unsafe (unsafeCrashWith)

-- TODO: replace with the puzzle's real input shape.
type Input = List String

inputP :: Parser String Input
inputP = takeWhile1 notEol `sepEndBy` eol
  where
  notEol c = c /= codePointFromChar '\r' && c /= codePointFromChar '\n'
  eol = void (string "\r\n" <|> string "\n")

part1 :: Input -> Int
part1 _ = unsafeCrashWith "Day01.part1: not implemented"
