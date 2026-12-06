import gleam/int
import gleam/list
import gleam/io
import simplifile
import day01

pub fn main() -> Nil {
  day01.files()
  |> list.each(fn(filename) {
    case simplifile.read(filename) {
      Ok(input) -> {
    let #(part1, part2) = day01.day01(input)
    io.println(filename <> " part 1: " <> int.to_string(part1))
    io.println(filename <> " part 2: " <> int.to_string(part2))

      }
      _ -> io.println("ccould not read " <> filename)
    }
  })
}
