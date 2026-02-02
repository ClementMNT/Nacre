import gleam/string
import gleam/io
import gleam/erlang

// Reed-Eval-Print-Loop
fn repl() {
    io.print("$ ")
    let assert Ok(command) = erlang.get_line("")
    let c = string.trim(command)
    io.println(c <> ": command not found")
    repl()
}

pub fn main() {
    repl()
}
