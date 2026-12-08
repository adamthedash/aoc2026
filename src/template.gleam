import gleam/string
import shared.{type Part}

/// Puzzle input
type InputA =
  String

fn prep_data_a(contents: String) -> InputA {
  // Parsing
  contents
  |> string.trim
}

fn a(input: InputA) -> Int {
  todo
}

type InputB =
  InputA

const prep_data_b = prep_data_a

fn b(input: InputB) -> Int {
  todo
}

pub fn pipeline(part: Part) -> fn(String) -> Int {
  case part {
    shared.One -> fn(file) { file |> prep_data_a |> a }
    shared.Two -> fn(file) { file |> prep_data_b |> b }
  }
}
