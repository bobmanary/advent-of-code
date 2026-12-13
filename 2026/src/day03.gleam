import simplifile
import gleam/result
import gleam/function
import gleam/dict.{type Dict}
import gleam/string
import gleam/list
import gleam/io
import gleam/int
import gleam/bool

import bool_grid.{type BoolGrid, get_value, get_next_point}
import day

pub fn export() {
  let tests = case simplifile.get_files("inputs") {
    Ok(files) -> {
      list.filter(files, fn(filename) {
        string.starts_with(filename, "inputs/03_test")
      })
    }
    _ -> []
  }
  |> list.sort(by: string.compare)

  let inputs = list.append(tests, ["inputs/03.txt"])
  // let inputs = ["inputs/03_test5_2sq"]
  day.Day(
    3,
    // ["inputs/03_test_part2_3_1sq"],
    inputs,
    // ["inputs/03_test_part2_5_6sq"],
    // ["inputs/03_test1.txt"],//, "inputs/03.txt"],
    fn (a, b, c) {day03(a, b, c)}
  )
}

pub fn day03(input: String, part1: Bool, part2: Bool) -> #(Int, Int) {
  let map = parse(input)

  case size(map) {
    Ok(#(width, height)) -> {
      let grid = bool_grid.BoolGrid(map, width, height)
      #(
        day.maybe(part1, fn () {count_squares(map, width, height, 0, 0)}, 0),
        day.maybe(part2, fn () {count_squares2(grid, Ok(bool_grid.Point(x: 0, y: 0)))}, 0)
      )
    }
    _ -> #(-1, -1)
  }
}

fn size(map: Dict(Int, Dict(Int, Bool))) -> Result(#(Int, Int), Nil) {
  let height = dict.size(map)
  use first_row <- result.try(dict.get(map, 0))
  let width = dict.size(first_row)
  // let assert Ok(wtf) = dict.get(map, 0)
  // let width = case dict.get(map, 0) |> dict.size() {
  //   Ok(row) -> dict.size(row)
  //   _ -> 0
  // }
  //
  Ok(#(width, height))
}

// return a 2D dict of dicts keyed by coordinate
fn parse(input: String) -> Dict(Int, Dict(Int, Bool)) {
  let row_dict: Dict(Int, Dict(Int, Bool)) = dict.new()

  input
    |> string.trim()
    |> string.split("\n")
    |> list.map(fn(row) {
      let chars = string.split(row, "")

      let col_dict: Dict(Int, Bool) = dict.new()
      populate_dict_by_index(col_dict, chars, 0, fn(char) {char == "#"})
    })
    |> populate_dict_by_index(row_dict, _, 0, function.identity)

}

fn populate_dict_by_index(main_dict, main_list, index, mapper) -> Dict(Int, value) {
  case main_list {
    [first, ..rest] -> {
      populate_dict_by_index(dict.insert(main_dict, index, mapper(first)), rest, index + 1, mapper)
    }
    [] -> main_dict
  }
}

fn to_s(n: Int) -> String {
  int.to_string(n)
}

fn p_to_s(p: bool_grid.Point) -> String {
  to_s(p.x) <> "," <> to_s(p.y)
}

fn print(line: String) -> Nil {
  // io.println(line)
  Nil
}

fn count_squares(map, width, height, x, y) -> Int {
  let _ = print("starting at " <> to_s(x) <> "," <> to_s(y))
  case x, y {
    x, y if x < width && y < height -> {
      squares_from_xy(map, width, height, x, y, 1) + count_squares(map, width, height, x + 1, y)
    }
    _, y if y >= height -> {
      let _ = print("  exceeded height")
      0
    }
    x, _ if x >= width -> {
      let _ = print("  next line")
      count_squares(map, width, height, 0, y + 1)
    }
    // #(_, _) if y >= height -> 0
    _, _ -> 0
  }
}

fn squares_from_xy(map, width, height, x, y, offset) -> Int {
  let _ = print("  with offset " <> to_s(offset))
  case x + offset < width && y + offset < height {
    True -> {
      let tl = is_tree(map, x, y)
      let tr = is_tree(map, x + offset, y)
      let br = is_tree(map, x + offset, y + offset)
      let bl = is_tree(map, x, y + offset)

      case tl && tr && br && bl {
        True -> {
          let _ = print( "    found square")
          1 + squares_from_xy(map, width, height, x, y, offset + 1)
        }
        False -> squares_from_xy(map, width, height, x, y, offset + 1)
      }
    }
    False -> {
      let _ = print("  offset outside")
      0
    }
  }
}

fn count_squares2(grid: BoolGrid, maybe_p1: Result(bool_grid.Point, Nil)) -> Int {
  case maybe_p1 {
    Ok(p1) -> {
      let _ = print("starting from " <> p_to_s(p1))
      case bool_grid.get_next_point_right_of(grid, p1, p1) {
        Ok(p2) -> {
          let _ = print("  p2 " <> p_to_s(p2) <> " is valid")
          squares_from_xy2(grid, p1, p2) + count_squares2(grid, get_next_point(grid, p1))
        }
        _ -> 0
      }
    }
    _ -> 0
  }
}

fn squares_from_xy2(grid: BoolGrid, p1: bool_grid.Point, p2: bool_grid.Point) -> Int {
  case get_value(grid, p1) {
    Ok(is_tree) if is_tree -> {
      let t = find_translation(p1, p2)
      let p3 = bool_grid.Point(p2.x - t.y, p2.y + t.x)
      let p4 = bool_grid.Point(p3.x - t.x, p3.y - t.y)

      let found = case result.all([get_value(grid, p2), get_value(grid, p3), get_value(grid, p4)]) {
        Ok([True, True, True]) -> {
          let _ = print("  found square at " <> p_to_s(p1) <> " " <> p_to_s(p2) <> " " <> p_to_s(p3) <> " " <> p_to_s(p4))
          1
        }
        _ -> 0
      }

      case bool_grid.get_next_point_right_of(grid, p2, p1) {
        Ok(next_p2) -> found + squares_from_xy2(grid, p1, next_p2)
        _ -> found
      }
    }
    _ -> {
      0
    }
  }
}

fn find_translation(p1: bool_grid.Point, p2: bool_grid.Point) -> bool_grid.Point {
  bool_grid.Point(p2.x - p1.x, p2.y - p1.y)
}

fn is_tree(map, x, y) {
  case dict.get(map, y) {
    Ok(row) -> {
      case dict.get(row, x) {
        Ok(cell) -> cell
        _ -> False
      }
    }
    _ -> False
  }
}
