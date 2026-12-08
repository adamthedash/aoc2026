import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import shared.{type Part}

/// Puzzle input
type InputA =
  List(Button)

type Button {
  // [A]
  Append(Int)
  // [bksp]
  Remove
  // [*A]
  Mul(Int)
  // [/A]
  Div(Int)
  // [A->B]
  Change(Int, Int)
  // [oct]
  Oct
}

fn prep_data_a(contents: String) -> InputA {
  // Parsing
  contents
  |> string.trim
  |> string.split(" ")
  |> list.map(fn(button) {
    let button =
      button |> string.remove_prefix("[") |> string.remove_suffix("]")

    case button {
      "oct" -> Oct
      "bksp" -> Remove
      "*" <> d -> {
        d |> shared.parse_int |> Mul
      }
      "/" <> d -> {
        d |> shared.parse_int |> Div
      }
      _ -> {
        case string.split(button, "->") |> list.map(shared.parse_int) {
          [from, to] -> Change(from, to)
          [d] -> Append(d)
          _ -> panic
        }
      }
    }
  })
  |> echo
}

fn apply_button(acc: Int, button: Button) -> Int {
  case button {
    Append(d) -> acc * 10 + d
    Remove -> acc / 10
    Mul(m) -> acc * m
    Div(d) -> acc / d
    Change(from, to) ->
      acc
      |> int.to_string()
      |> string.replace(from |> int.to_string(), to |> int.to_string())
      |> shared.parse_int()
    Oct -> acc |> int.to_base8() |> shared.parse_int()
  }
}

fn a(input: InputA) -> Int {
  let times =
    shared.partial_permutations(input, 3)
    |> list.fold(set.new(), fn(acc, sequence) {
      let time = sequence |> list.fold(0, apply_button)

      acc |> set.insert(time)
    })
    |> set.to_list()
    |> list.reduce(int.add)
    |> result.unwrap(0)

  times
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
