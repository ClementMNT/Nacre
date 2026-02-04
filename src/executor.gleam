import builtins.{builtins}
import gleam/dict
import gleam/io
import gleam/string
import types.{type Action, Continue}

fn run_command(name: String, args: List(String)) -> Action {
  let cmd = dict.get(builtins(), name)
  case cmd {
    Ok(command) -> command(args)
    Error(_) -> {
      io.println(name <> ": command not found")
      Continue
    }
  }
}

pub fn execute(input: String) -> Action {
  case string.split(input, " ") {
    [] -> Continue
    [name, ..args] -> run_command(name, args)
  }
}
