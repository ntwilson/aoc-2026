module Test.Day01Spec (spec) where

import Prelude

import Control.Monad.Error.Class (throwError)
import Data.Either (either)
import Day01 (inputP, part1)
import Effect.Exception (error)
import Parse (parseText)
import Test.Spec (Spec, describe, pending')
import Test.Spec.Assertions (shouldEqual)

-- TODO: paste the puzzle's example input.
exampleInput :: String
exampleInput = "TODO\n"

spec :: Spec Unit
spec = describe "part1" do
  pending' "solves the example" do
    -- BIND, DON'T <$>: STRICT EVALUATION WOULD RUN part1 WHILE BUILDING THE SPEC TREE.
    input <- either (throwError <<< error) pure (parseText inputP exampleInput)
    part1 input `shouldEqual` 0
