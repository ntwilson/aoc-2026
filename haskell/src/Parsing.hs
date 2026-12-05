module Parsing (Parser, parseText) where

import Relude
import Text.Megaparsec (Parsec, eof, errorBundlePretty, parse)

type Parser = Parsec Void Text

-- | Requires the parser to consume the whole input.
parseText :: Parser a -> FilePath -> Text -> Either Text a
parseText p name = first (toText . errorBundlePretty) . parse (p <* eof) name
