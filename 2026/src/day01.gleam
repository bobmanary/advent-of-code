import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import day

pub fn export() {
  day.Day(
    1,
    ["inputs/01_test.txt", "inputs/01.txt"],
    day01(_)
  )
}

pub fn day01(file_contents) -> #(Int, Int)  {
  let input = parse(file_contents)
  #(part1(input), part2(input))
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
