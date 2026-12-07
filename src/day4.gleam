import gleam/int
import gleam/list
import gleam/result
import gleam/string
import shared.{type Part}

/// Puzzle input
type InputA =
  List(List(Char))

type Char {
  Any
  Known(String)
}

fn prep_data_a(contents: String) -> InputA {
  // Parsing
  contents
  |> string.trim
  |> string.split("\n")
  |> list.map(fn(row) {
    row
    |> string.to_graphemes()
    |> list.map(fn(char) {
      case char {
        "?" -> Any
        c -> Known(c)
      }
    })
  })
}

/// "Paint" a barcode in repeating strips onto a fixed width canvas.
/// If there are any conflicts during this, then this cycle length cannot work.
fn try_pattern(pattern: List(Char), barcode: List(Char)) -> Bool {
  let pattern =
    list.zip(pattern, barcode)
    |> list.try_fold(list.new(), fn(acc, item) {
      let #(p, b) = item

      case p, b {
        _, Any -> {
          // Barcode doesn't care
          Ok([p, ..acc])
        }
        Any, Known(_) -> {
          // Fill in with barcode char
          Ok([b, ..acc])
        }
        Known(_), Known(_) if p == b -> {
          // Barcode matches pattern
          Ok([p, ..acc])
        }
        Known(_), Known(_) -> {
          Error(Nil)
          // Mismatch
        }
      }
    })

  case pattern {
    Error(_) -> {
      // Mismatch
      False
    }
    Ok(pattern) -> {
      // Crop start of barcode and recurse
      let pattern = pattern |> list.reverse()
      let barcode = barcode |> list.drop(pattern |> list.length())

      case barcode |> list.is_empty() {
        True -> True
        False -> try_pattern(pattern, barcode)
      }
    }
  }
}

fn find_min_pattern(barcode: List(Char), pattern_length: Int) -> Int {
  case try_pattern(list.repeat(Any, pattern_length), barcode) {
    True -> pattern_length
    False -> find_min_pattern(barcode, pattern_length + 1)
  }
}

fn a(rows: InputA) -> Int {
  rows
  |> list.map(find_min_pattern(_, 1))
  |> list.reduce(int.add)
  |> result.unwrap(0)
}

type InputB =
  List(Char)

fn prep_data_b(contents: String) -> InputB {
  // Parsing
  contents
  |> string.trim
  |> string.replace("\n", "")
  |> string.to_graphemes()
  |> list.map(fn(char) {
    case char {
      "?" -> Any
      c -> Known(c)
    }
  })
}

fn b(barcode: InputB) -> Int {
  find_min_pattern(barcode, 1)
}

pub fn pipeline(part: Part) -> fn(String) -> Int {
  case part {
    shared.One -> fn(file) { file |> prep_data_a |> a }
    shared.Two -> fn(file) { file |> prep_data_b |> b }
  }
}
