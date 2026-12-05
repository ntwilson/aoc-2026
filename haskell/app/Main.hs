module Main (main) where

import Day01 qualified
import Parsing (Parser, parseText)
import Relude

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["1", "1"] -> run "input/day01.txt" Day01.inputP Day01.part1
    _ -> die "usage: aoc2026 <day> <part>"

run :: Show b => FilePath -> Parser a -> (a -> b) -> IO ()
run path p solve = do
  text <- decodeUtf8 <$> readFileBS path
  case parseText p path text of
    Left err -> die (toString err)
    Right input -> print (solve input)
