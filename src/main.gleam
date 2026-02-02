import gleam/string
import gleam/io
import gleam/erlang

pub fn main() {
    io.print("$ ")
    let assert Ok(command) = erlang.get_line("")
    let c = string.trim(command)
    io.println(c <> ": command not found")
}
