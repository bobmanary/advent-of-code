pub type Day {
  Day(
    day: Int,
    files: List(String),
    run: fn(String, Bool, Bool) -> #(Int, Int)
  )
}

pub fn maybe(condition, expression: fn () -> value, else_value: value) -> value {
  case condition {
    True -> expression()
    _ -> else_value
  }
}
