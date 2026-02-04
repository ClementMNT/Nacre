import envoy
import gleam/dict
import gleam/erlang
import gleam/io
import gleam/result
import gleam/set
import gleam/string
import simplifile

type Action {
  Continue
  Stop(Int)
}

fn is_executable_file(path: String) -> Bool {
  case simplifile.file_info(path) {
    Ok(info) -> {
      let is_file = simplifile.file_info_type(info) == simplifile.File
      let perm = simplifile.file_info_permissions(info)
      let is_executable = set.contains(perm.user, simplifile.Execute)
      is_file && is_executable
    }
    Error(_) -> False
  }
}

fn search_dirs(dirs: List(String), name: String) -> Result(String, Nil) {
  case dirs {
    [] -> Error(Nil)
    [head, ..rest] -> {
      let path = head <> "/" <> name
      case is_executable_file(path) {
        True -> Ok(path)
        _ -> search_dirs(rest, name)
      }
    }
  }
}

fn find_in_path(name: String) -> Result(String, Nil) {
  use path <- result.try(envoy.get("PATH"))
  let dirs = string.split(path, ":")
  search_dirs(dirs, name)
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
      case dict.has_key(builtins(), name), find_in_path(name) {
        True, _ -> io.println(name <> " is a shell builtin")
        False, Ok(path) -> io.println(name <> " is " <> path)
        False, Error(_) -> io.println(name <> ": not found")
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
  let cmd = dict.get(builtins(), name)
  case cmd {
    Ok(command) -> command(args)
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
