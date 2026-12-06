use std::fmt::Display;
use std::process::ExitCode;

use aoc2026::day01;
use aoc2026::parsing::parse_text;
use winnow::Parser;
use winnow::error::{ContextError, ErrMode};

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let result = match args.iter().map(String::as_str).collect::<Vec<_>>()[..] {
        ["1", "1"] => run("input/day01.txt", day01::input_p, |i| day01::part1(&i)),
        _ => Err("usage: aoc2026 <day> <part>".to_owned()),
    };
    match result {
        Ok(answer) => {
            println!("{answer}");
            ExitCode::SUCCESS
        }
        Err(err) => {
            eprintln!("{err}");
            ExitCode::FAILURE
        }
    }
}

fn run<'s, A, B: Display>(
    path: &str,
    p: impl Parser<&'s str, A, ErrMode<ContextError>>,
    solve: impl FnOnce(A) -> B,
) -> Result<String, String> {
    // LEAKED SO PARSED INPUT CAN BORROW FROM THE TEXT FOR THE PROCESS'S LIFETIME.
    let text: &'s str = std::fs::read_to_string(path)
        .map_err(|e| format!("{path}: {e}"))?
        .leak();
    parse_text(p, text).map(|input| solve(input).to_string())
}
