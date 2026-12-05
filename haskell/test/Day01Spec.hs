module Day01Spec (spec) where

import Day01 (inputP, part1)
import Parsing (parseText)
import Relude
import Test.Hspec

-- TODO: paste the puzzle's example input.
exampleInput :: Text
exampleInput = "TODO\n"

spec :: Spec
spec = describe "part1" $
  it "solves the example" $ do
    pendingWith "fill in the example input and expected answer"
    (part1 <$> parseText inputP "example" exampleInput) `shouldBe` Right 0
