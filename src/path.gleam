// src/path.gleam
import envoy
import gleam/result
import gleam/set
import gleam/string
import simplifile

pub fn is_executable_file(path: String) -> Bool {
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

pub fn find_in_path(name: String) -> Result(String, Nil) {
  use path <- result.try(envoy.get("PATH"))
  let dirs = string.split(path, ":")
  search_dirs(dirs, name)
}
