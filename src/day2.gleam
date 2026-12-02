import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import shared.{type Part}
import simplifile

pub fn load_data(filename: String) -> List(String) {
  let assert Ok(contents) = simplifile.read(filename)
  contents |> string.trim |> string.to_graphemes
}

const waypoints = ["r", "o", "y", "g", "b", "v"]

/// Create LUT for graph edge distances
fn create_edges() -> Dict(#(String, String), Int) {
  let way_indices = list.index_map(waypoints, fn(x, i) { #(x, i) })
  let way_index = fn(w) { list.key_find(way_indices, w) |> result.unwrap(0) }

  let edges =
    waypoints
    |> list.combination_pairs
    |> list.flat_map(fn(pair) { [pair, #(pair.1, pair.0)] })
    |> list.map(fn(pair) {
      let dist =
        way_index(pair.1) - way_index(pair.0)
        |> int.modulo(list.length(waypoints))
        |> result.unwrap(0)

      #(pair, dist)
    })
    |> dict.from_list

  edges
}

pub fn a(program: List(String)) -> Int {
  let edges = create_edges()

  // Walk through program and sum edge weights
  let #(_, answer) =
    program
    |> list.fold(#("r", 0), fn(acc, to) {
      let #(from, count) = acc

      let dist = #(from, to) |> dict.get(edges, _) |> result.unwrap(6)

      #(to, count + dist)
    })

  answer
}

fn move_recursive(
  from: String,
  moves: Dict(String, Int),
  moved: Int,
  dist: fn(String, String) -> Int,
) -> Int {
  let farthest =
    moves
    |> dict.filter(fn(_, count) { count > 0 })
    |> dict.keys
    |> list.max(fn(to0, to1) { int.compare(dist(from, to0), dist(from, to1)) })

  case farthest {
    Ok(to) -> {
      // Decrement a move
      let moves =
        moves
        |> dict.upsert(to, fn(x) {
          case x {
            option.Some(x) -> x - 1
            option.None -> 0
          }
        })

      move_recursive(to, moves, moved + dist(from, to), dist)
    }
    Error(_) -> {
      // we're done, no more moves left
      moved
    }
  }
}

pub fn b(program: List(String)) -> Int {
  let edges = create_edges()

  let get_dist = fn(from, to) {
    edges |> dict.get(#(from, to)) |> result.unwrap(6)
  }

  // Count all of the moves we have
  let moves = shared.count(program)

  let answer = move_recursive("r", moves, 0, get_dist)

  answer
}

pub fn pipeline(part: Part) -> fn(String) -> Int {
  case part {
    shared.One -> fn(file) { file |> load_data |> a }
    shared.Two -> fn(file) { file |> load_data |> b }
  }
}
