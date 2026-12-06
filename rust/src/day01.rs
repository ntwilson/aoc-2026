use winnow::ascii::line_ending;
use winnow::combinator::{repeat, terminated};
use winnow::prelude::*;
use winnow::token::take_till;

// TODO: replace with the puzzle's real input shape.
pub type Input<'s> = Vec<&'s str>;

pub fn input_p<'s>(input: &mut &'s str) -> ModalResult<Input<'s>> {
    repeat(0.., terminated(take_till(1.., ['\r', '\n']), line_ending)).parse_next(input)
}

pub fn part1(_input: &Input) -> i64 {
    todo!("day01::part1")
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::parsing::parse_text;

    // TODO: paste the puzzle's example input.
    const EXAMPLE_INPUT: &str = "TODO\n";

    #[test]
    #[ignore = "fill in the example input and expected answer"]
    fn part1_solves_the_example() {
        let input = parse_text(input_p, EXAMPLE_INPUT).unwrap();
        assert_eq!(part1(&input), 0);
    }
}
