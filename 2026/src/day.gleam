pub type Day {
  Day(
    day: Int,
    files: List(String),
    run: fn(String) -> #(Int, Int)
  )
}
