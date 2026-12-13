import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import day

pub fn export() {
  day.Day(
    1,
    ["inputs/01_test.txt", "inputs/01.txt"],
    fn (a, b, c) {day01(a, b, c)}
  )
}

pub fn day01(file_contents, run_part1, run_part2) -> #(Int, Int)  {
  let input = parse(file_contents)
  #(
    day.maybe(run_part1, fn() {part1(input)}, 0),
    day.maybe(run_part2, fn() {part2(input)}, 0)
  )
}

fn parse(contents) {
  contents
  |> string.trim()
  |> string.split("\n")
  |> list.map(fn(str) {
    let assert Ok(i) = int.parse(str)
    i
  })
}

fn part1(input : List(Int)) -> Int {
  input
  |> sort()
  |> list.reverse()
  |> list.take(3)
  |> list.reduce(fn(acc, x) {acc * x})
  |> fn(result){
    case result {
      Ok(num) -> num
      _ -> -1
    }
  }
}

fn part2(input : List(Int)) -> Int {
  input
  |> sort()
  |> list.take(3)
  |> list.reduce(fn(acc, x) {acc * x})
  |> fn(result) {
    case result {
      Ok(num) -> num
      _ -> -1
    }
  }
}

fn sort(input) {
  input
  |> list.group(by: fn(i) {i})
  |> dict.to_list()
  |> list.map(fn(pair) {
    let #(key, sublist) = pair
    #(key, list.count(sublist, fn(_) {True}))
  })
  |> list.sort(by: fn(pair1, pair2) {
    let #(_, count1) = pair1
    let #(_, count2) = pair2
    int.compare(count1, count2)
  })
  |> list.map(fn(pair){
    let #(key, _) = pair
    key
  })
}
