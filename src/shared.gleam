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
