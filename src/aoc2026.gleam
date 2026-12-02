import argv
import day1
import day2
import gleam/int
import gleam/io
import shared

pub type Data {
  Example
  Real
}

pub fn main() {
  let args = argv.load().arguments

  let part = case args {
    [_, "1", ..] -> shared.One
    [_, "2", ..] -> shared.Two
    _ -> panic
  }
  let data = case args {
    [_, _, "ex"] -> Example
    [_, _] -> Real
    _ -> panic
  }
  let assert [day, ..] = args

  let data_file =
    case data {
      Example -> "data/day" <> day <> "_ex.txt"
      Real -> "data/day" <> day <> ".txt"
    }
    |> echo

  let answer =
    data_file
    |> case day {
      "1" -> day1.pipeline(part)
      "2" -> day2.pipeline(part)
      _ -> panic
    }

  io.println(int.to_string(answer))
}
