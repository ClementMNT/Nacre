import gleam/erlang/process
import gleam/result
import gleam/string
import gleam/io
import gleam/erlang



// Reed-Eval-Print-Loop
fn repl() {
    io.print("$ ")
    let command = erlang.get_line("")
    |> result.unwrap("")
    |> string.trim()
    case command {
        "exit" -> process.send_exit
        _ -> {
            io.println(command <> ": command not found")
            repl()
        }
    }

}

pub fn main() {
    repl()
}
