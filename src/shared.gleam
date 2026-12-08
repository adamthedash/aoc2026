import gleam/dict.{type Dict}
import gleam/int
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

/// Parse int and panic on failure
pub fn parse_int(x: String) -> Int {
  let assert Ok(x) = int.parse(x)
  x
}

/// Permutations of size 1-k with replacement
pub fn partial_permutations(items: List(a), k: Int) -> List(List(a)) {
  case k {
    0 -> []
    _ ->
      list.flatten([permutations(items, k), partial_permutations(items, k - 1)])
  }
}

/// Permutations of size k with replacement
pub fn permutations(items: List(a), k: Int) -> List(List(a)) {
  permutations_rec([], items, k)
}

fn permutations_rec(acc: List(a), items: List(a), k: Int) -> List(List(a)) {
  case k {
    0 -> []
    1 -> list.map(items, list.prepend(acc, _))
    _ -> {
      items
      |> list.flat_map(fn(x) { permutations_rec([x, ..acc], items, k - 1) })
    }
  }
}
