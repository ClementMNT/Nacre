import executor.{execute}
import gleam/erlang
import gleam/io
import gleam/result
import gleam/string
import types.{Continue, Stop}

fn repl() -> Int {
  io.print("$ ")
  let input =
    erlang.get_line("")
    |> result.unwrap("")
    |> string.trim()

  case execute(input) {
    Continue -> repl()
    Stop(code) -> code
  }
}

pub fn main() {
  repl()
}
