use winnow::Parser;
use winnow::error::{ContextError, ErrMode};

/// Requires the parser to consume the whole input.
pub fn parse_text<'s, O>(
    mut p: impl Parser<&'s str, O, ErrMode<ContextError>>,
    text: &'s str,
) -> Result<O, String> {
    p.parse(text).map_err(|e| e.to_string())
}
