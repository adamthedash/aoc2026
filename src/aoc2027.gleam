import argv
import day1

pub fn main() {
  let args = argv.load().arguments

  let data_file =
    case args {
      [day, _, "ex"] -> "data/day" <> day <> "_ex.txt"
      [day, _] -> "data/day" <> day <> ".txt"
      _ -> panic
    }
    |> echo

  let load_data = case args {
    ["1", ..] -> day1.load_data
    _ -> panic
  }

  let process = case args {
    ["1", "1", ..] -> day1.run_a
    ["1", "2", ..] -> day1.run_b
    _ -> panic
  }

  let answer = data_file |> load_data |> process

  echo answer
}
