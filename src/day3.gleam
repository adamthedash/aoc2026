import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set
import gleam/string
import shared.{type Part}

/// Puzzle input
type Input =
  List(List(Cell))

type Cell {
  Empty
  Tree
}

fn prep_data(contents: String) -> Input {
  // Parsing
  let grid =
    contents
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(row) {
      row
      |> string.to_graphemes()
      |> list.map(fn(char) {
        case char {
          "." -> Empty
          "#" -> Tree
          _ -> panic
        }
      })
    })

  grid
}

fn a(grid: Input) -> Int {
  // 1) we're looking for squares, so sides lengths are the same
  // 2) Squares can share corners, be nested, etc.
  // 3) There is 1x1 possible squares of size NxN, 2x2 of size (N-1)x(N-1), ..., (N-1)x(N-1) of size 2x2
  // 4) Trees are sparse in the real data

  // Approach #1:
  // Visit each tree, treating it as the top-left node
  // Walk along trees to the right of it, treating them as the top-right node
  //    We now know the indices of bottom two trees, since it has to be a square
  // Check if other two trees exist

  // Create (row, col) LUT for trees
  let trees =
    grid
    |> list.index_map(fn(row, i) {
      row
      |> list.index_map(fn(cell, j) { #(i, j, cell) })
    })
    |> list.flatten()
    |> list.filter(fn(item) { item.2 == Tree })
    |> list.map(fn(item) { #(item.0, item.1) })
    |> set.from_list()

  // Create row -> [column] LUT for trees
  // columns left-right sorted
  let row_trees =
    trees
    |> set.to_list()
    |> list.fold(dict.new(), fn(acc, coord) {
      let #(row, col) = coord

      acc
      |> dict.upsert(row, fn(x) {
        case x {
          option.Some(cols) -> [col, ..cols]
          option.None -> [col]
        }
      })
    })
    |> dict.map_values(fn(_, cols) { list.sort(cols, int.compare) })

  let squares =
    row_trees
    |> dict.to_list()
    |> list.map(fn(entry) {
      let #(row, cols) = entry

      check_row(row, cols, trees)
    })
    |> list.reduce(int.add)
    |> result.unwrap(0)

  squares
}

/// Checks an entire row
fn check_row(top: Int, cols: List(Int), trees: set.Set(#(Int, Int))) -> Int {
  case cols |> shared.split_once() {
    Error(_) -> {
      // <2 trees on this row, so can't make a square
      0
    }

    Ok(#(left, rights)) -> {
      let squares = check_recursive(top, left, rights, trees)
      squares + check_row(top, rights, trees)
    }
  }
}

/// Checks a row from a given top-left corner
fn check_recursive(
  top: Int,
  left: Int,
  rights: List(Int),
  trees: set.Set(#(Int, Int)),
) -> Int {
  case rights |> shared.split_once() {
    Error(_) -> {
      // No more candidate rights
      0
    }

    Ok(#(right, rights)) -> {
      // Check bottom l/r
      let width = right - left
      let bottom = top + width

      let square = case
        trees |> set.contains(#(bottom, left))
        && trees |> set.contains(#(bottom, right))
      {
        True -> {
          1
        }
        False -> 0
      }

      square + check_recursive(top, left, rights, trees)
    }
  }
}

fn b(_grid: Input) -> Int {
  // From top-left, search for top-right in 0-45 degree down. i.e. offset x >= offset y
  // If offset y > pos x, it'll be invalid - bottom-left will be out of area

  0
}

pub fn pipeline(part: Part) -> fn(String) -> Int {
  case part {
    shared.One -> fn(file) { file |> prep_data |> a }
    shared.Two -> fn(file) { file |> prep_data |> b }
  }
}
