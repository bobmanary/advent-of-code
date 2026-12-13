import gleam/option.{type Option, Some}
import gleam/order
import gleam/int
import gleam/bit_array
import gleam/list
import gleam/string
import gleam/io
import gleam/dict.{type Dict}
import day

pub fn export() {
  day.Day(
    2,
    ["inputs/02_test0.txt", "inputs/02_test1.txt", "inputs/02_test2.txt", "inputs/02_test3.txt", "inputs/02_test4.txt", "inputs/02_test5.txt", "inputs/02_test6.txt", "inputs/02_test7.txt", "inputs/02.txt"],
    fn(a, b, c) {day02(a, b, c)}
  )
}

pub fn day02(file_contents, part1, part2) -> #(Int, Int) {
  let program = parse(file_contents)

  let program2 = count_colours(program)
  #(
    day.maybe(part1, fn () {travel(program, 0, 1)}, 0),
    day.maybe(part2, fn () {travel2(program2, 0, 1)}, 0)
  )
}

fn parse(contents) {
  contents
    |> string.trim()
    |> bit_array.from_string()
    |> convert_bytes([])
}

fn convert_bytes(bits : BitArray, acc: List(Int)) {
  case bits {
    <<byte, rest:bytes>> -> convert_bytes(rest, [char_to_int(byte), ..acc])
    _ -> list.reverse(acc)
  }
}

fn travel(program, travelled, current) {
  case program {
    [next, ..rest] -> {
      travel(rest, travelled + distance_to_next(current, next), next)
    }
    [] -> travelled
  }
}

fn char_to_int(byte) -> Int {
  case byte {
    114 -> 1 // r
    111 -> 2 // o
    121 -> 3 // y
    103 -> 4 // g
    98 -> 5  // b
    118 -> 6 // v
    _ -> 0
  }
}

fn travel2(program: Dict(Int, Int), travelled, current) -> Int {
  case dict.values(program) |> list.unique() {
    [0] -> travelled
    _ -> {
      let #(program, next) = take_longest(program, current)
      travel2(
        program, travelled + distance_to_next(current, next), next
      )
    }
  }
}

fn distance_to_next(from: Int, to: Int) {
  let result = case int.compare(from, to) {
    order.Eq -> 6
    order.Gt -> 6 + to - from
    order.Lt -> to - from
  }
  result
}

fn count_colours(program: List(Int)) -> Dict(Int, Int) {
  let colour_counts: Dict(Int, Int) = dict.new()

  let increment = fn(value: Option(Int)){
    case value {
      Some(n) -> n + 1
      option.None -> 1
    }
  }

  list.fold(program, colour_counts, fn(acc, colour) {
    dict.upsert(acc, colour, increment)
  })
}

fn take_longest(program: Dict(Int, Int), current: Int) -> #(Dict(Int, Int), Int) {
  let priority = case current {
    1 -> [1,6,5,4,3,2]
    2 -> [2,1,6,5,4,3]
    3 -> [3,2,1,6,5,4]
    4 -> [4,3,2,1,6,5]
    5 -> [5,4,3,2,1,6]
    6 | _ -> [6,5,4,3,2,1]
  }

  find_longest(program, priority)
}

fn find_longest(program: Dict(Int, Int), priority: List(Int)) -> #(Dict(Int, Int), Int) {
  case priority {
    [first, ..rest] -> {
      case dict.get(program, first) {
        Ok(count) if count > 0 -> {
          #(dict.insert(program, first, count - 1), first)
        }
        _ -> find_longest(program, rest)
      }
    }
    [] -> {
      io.println("bad, should not happen")
      #(program, 0)
    }
  }
}
