import argv
import day1
import day2
import day3
import day4
import day5
import gleam/int
import gleam/io
import shared
import simplifile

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

  let assert Ok(data) =
    case data {
      Example -> "data/day" <> day <> "_ex.txt"
      Real -> "data/day" <> day <> ".txt"
    }
    |> echo
    |> simplifile.read()

  let answer =
    data
    |> case day {
      "1" -> day1.pipeline(part)
      "2" -> day2.pipeline(part)
      "3" -> day3.pipeline(part)
      "4" -> day4.pipeline(part)
      "5" -> day5.pipeline(part)
      _ -> panic
    }

  io.println(int.to_string(answer))
}
