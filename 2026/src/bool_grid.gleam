import gleam/bool
import gleam/io
import gleam/result
import gleam/dict.{type Dict}

pub type BoolGrid {
  BoolGrid(
    rows: Dict(Int, Dict(Int, Bool)),
    width: Int,
    height: Int
  )
}

pub type Point {
  Point(
    x: Int,
    y: Int
  )
}

pub fn get_value(grid: BoolGrid, point: Point) -> Result(Bool, Nil) {
  let in_bounds = point.x >= 0 && point.y >= 0 && point.x < grid.width && point.y < grid.height
  case in_bounds {
    False -> Error(Nil)
    _ -> {
      use row <- result.try(dict.get(grid.rows, point.y))
      dict.get(row, point.x)
    }
  }
}

pub fn get_next_point(grid: BoolGrid, point: Point) -> Result(Point, Nil) {
  case point {
    _ if point.x + 1 < grid.width -> Ok(Point(point.x + 1, point.y))
    _ if point.y + 1 < grid.height -> Ok(Point(0, point.y + 1))
    _ -> Error(Nil)
  }
}

pub fn get_next_point_right_of(grid: BoolGrid, point: Point, reference: Point) -> Result(Point, Nil) {
  case point {
    _ if point.x + 1 < grid.width -> Ok(Point(point.x + 1, point.y))
    _ if point.y + 1 < grid.height -> Ok(Point(reference.x + 1, point.y + 1))
    _ -> Error(Nil)
  }
}
