import gleam/dict.{type Dict}
import gleam/list
import gleam/option

pub type Part {
  One
  Two
}

/// Count instances of items in a list
pub fn count(items: List(t)) -> Dict(t, Int) {
  list.fold(items, dict.new(), fn(acc, num) {
    dict.upsert(acc, num, fn(count) {
      case count {
        option.Some(x) -> x + 1
        option.None -> 1
      }
    })
  })
}

pub fn enumerate(items: List(t)) -> List(#(t, Int)) {
  items |> list.index_map(fn(x, i) { #(x, i) })
}

pub fn split_once(items: List(t)) -> Result(#(t, List(t)), Nil) {
  case items |> list.first(), items |> list.rest() {
    Ok(first), Ok(rest) -> Ok(#(first, rest))
    _, _ -> Error(Nil)
  }
}
