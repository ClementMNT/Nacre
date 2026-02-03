import gleam/dict
import gleam/erlang
import gleam/io
import gleam/result
import gleam/string

type Action {
  Continue
  Stop(Int)
}

fn builtin_exit(_args: List(String)) -> Action {
  Stop(0)
}

fn builtin_echo(args: List(String)) -> Action {
  io.println(string.join(args, " "))
  Continue
}

fn builtin_type(args: List(String)) -> Action {
    case args {
      [] -> Continue
      [name, ..rest] -> {
        case dict.has_key(builtins(), name) {
          True -> io.println(name <> " is a shell builtin")
          False -> io.println(name <> ": not found")
        }
        builtin_type(rest)
      }
    }
}

fn builtins() -> dict.Dict(String, fn(List(String)) -> Action) {
  dict.from_list([
    #("exit", builtin_exit),
    #("echo", builtin_echo),
    #("type", builtin_type),
  ])
}

fn run_command(name: String, args: List(String)) -> Action {
  case dict.get(builtins(), name) {
    Ok(cmd) -> cmd(args)
    Error(_) -> {
      io.println(name <> ": command not found")
      Continue
    }
  }
}

fn execute(input: String) -> Action {
  case string.split(input, " ") {
    [] -> Continue
    [name, ..args] -> run_command(name, args)
  }
}

fn repl() -> Int {
  io.print("$ ")
  let input = erlang.get_line("")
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
