import argv
import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/string
import simplifile

pub fn load_data(filename: String) -> List(Int) {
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

pub fn run_a(nums: List(Int)) -> Int {
  // Counting
  let counts =
    list.fold(nums, dict.new(), fn(acc, num) {
      dict.upsert(acc, num, fn(count) {
        case count {
          option.Some(x) -> x + 1
          option.None -> 1
        }
      })
    })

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

pub fn run_b(nums: List(Int)) -> Int {
  // Counting
  let counts =
    list.fold(nums, dict.new(), fn(acc, num) {
      dict.upsert(acc, num, fn(count) {
        case count {
          option.Some(x) -> x + 1
          option.None -> 1
        }
      })
    })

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
