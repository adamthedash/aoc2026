import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import shared.{type Part}
import simplifile

fn load_data(filename: String) -> List(Int) {
  // IO
  let assert Ok(contents) = simplifile.read(filename)

  // Parsing
  let nums =
    contents
    |> string.trim
    |> string.split("\n")
    |> list.filter_map(int.parse)

  nums
}

fn a(nums: List(Int)) -> Int {
  // Counting
  let counts = shared.count(nums)

  // Most common 3
  let answer =
    counts
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
    |> list.take(3)
    |> list.map(fn(kv) { kv.0 })
    |> int.product

  answer
}

fn b(nums: List(Int)) -> Int {
  // Counting
  let counts = shared.count(nums)

  // Most common 3
  let answer =
    counts
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
    |> list.take(3)
    |> list.map(fn(kv) { kv.0 })
    |> int.product

  answer
}

pub fn pipeline(part: Part) -> fn(String) -> Int {
  case part {
    shared.One -> fn(file) { file |> load_data |> a }
    shared.Two -> fn(file) { file |> load_data |> b }
  }
}
