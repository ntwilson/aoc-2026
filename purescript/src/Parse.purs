module Parse (parseText) where

import Prelude

import Data.Bifunctor (lmap)
import Data.Either (Either)
import Parsing (Parser, runParser)
import Parsing.String (eof)

-- | Requires the parser to consume the whole input.
parseText :: ∀ a. Parser String a -> String -> Either String a
parseText p text = lmap show (runParser text (p <* eof))
