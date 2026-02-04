import gleam/dict
import gleam/io
import gleam/string
import path.{find_in_path}
import types.{type Action, Continue, Stop}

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
      case dict.has_key(builtins(), name), find_in_path(name) {
        True, _ -> io.println(name <> " is a shell builtin")
        False, Ok(path) -> io.println(name <> " is " <> path)
        False, Error(_) -> io.println(name <> ": not found")
      }
      builtin_type(rest)
    }
  }
}

pub fn builtins() -> dict.Dict(String, fn(List(String)) -> Action) {
  dict.from_list([
    #("exit", builtin_exit),
    #("echo", builtin_echo),
    #("type", builtin_type),
  ])
}
