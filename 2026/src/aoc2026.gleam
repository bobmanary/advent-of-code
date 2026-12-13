import gleam/result
import gleam/int
import gleam/list
import gleam/io
import simplifile
import argv
import day
import day01
import day02
import day03

pub fn main() {
  case argv.load().arguments {
    [number, part] -> {
      use day_module <- result.try(get_module(number))
      let run_part1 = part == "1"
      let run_part2 = part == "2"
      run_day(day_module, run_part1, run_part2)
      Ok(Nil)
    }
    [number] -> {
      use day_module <- result.try(get_module(number))
      run_day(day_module, True, True)
      Ok(Nil)
    }
    _ -> {
      echo "all"
      run_all()
      Ok(Nil)
    }
  }
}

fn modules() {
  [
    day01.export(), day02.export(), day03.export()
  ]
}

fn run_all() {
  modules()
  |> list.each(fn(day_module) {
    run_day(day_module, True, True)
  })
}

fn get_module(number_str: String) -> Result(day.Day, Nil) {
  use day_number <- result.try(int.parse(number_str))
  let mods = modules()
  use mod <- result.try(list.find(mods, fn(mod){mod.day == day_number}))

  Ok(mod)
}

fn run_day(selected_day: day.Day, run_part1: Bool, run_part2: Bool) -> Nil {
  selected_day.files
  |> list.each(fn(filename) {
    case simplifile.read(filename) {
      Ok(input) -> {
        let #(part1, part2) = selected_day.run(input, run_part1, run_part2)
        day.maybe(run_part1, fn () {io.println(filename <> " part 1: " <> int.to_string(part1))}, Nil)
        day.maybe(run_part2, fn () {io.println(filename <> " part 2: " <> int.to_string(part2))}, Nil)
      }
      _ -> io.println("could not read " <> filename)
    }
  })
  Nil
}
