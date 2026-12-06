module Main (main) where

import Prelude

import Data.Array (drop)
import Data.Either (Either(..))
import Day01 as Day01
import Effect (Effect)
import Effect.Console (error, log)
import Node.Encoding (Encoding(..))
import Node.FS.Sync (readTextFile)
import Node.Process (argv, exit')
import Parse (parseText)
import Parsing (Parser)

main :: Effect Unit
main = do
  -- GO'S os.Args: ONLY THE EXE PRECEDES THE USER'S ARGS, UNLIKE NODE'S TWO.
  args <- drop 1 <$> argv
  case args of
    [ "1", "1" ] -> do
      log "Running Day 1 Problem 1"
      run "input/day01.txt" Day01.inputP Day01.part1
    _ -> die "usage: aoc2026 <day> <part>"

run :: ∀ a b. Show b => String -> Parser String a -> (a -> b) -> Effect Unit
run path p solve = do
  text <- readTextFile UTF8 path
  case parseText p text of
    Left err -> die err
    Right input -> log (show (solve input))

die :: ∀ a. String -> Effect a
die msg = error msg *> exit' 1
