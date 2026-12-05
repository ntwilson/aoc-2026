module Day01 (Input, inputP, part1) where

import Parsing (Parser)
import Relude
import Text.Megaparsec (sepEndBy, takeWhile1P)
import Text.Megaparsec.Char (eol)

-- TODO: replace with the puzzle's real input shape.
type Input = [Text]

inputP :: Parser Input
inputP = takeWhile1P (Just "line") (`notElem` ['\r', '\n']) `sepEndBy` eol

part1 :: Input -> Int
part1 _ = error "Day01.part1: not implemented"
