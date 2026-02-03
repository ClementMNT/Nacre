import gleam/erlang
import gleam/io
import gleam/result
import gleam/string

type Action {
    Continue
    Stop(Int)
}

fn execute(input: String) -> Action {
    case string.split(input, " ") {
        ["exit"] -> Stop(0)
        ["echo", ..rest] -> {
            io.println(string.join(rest, " "))
            Continue
        }
        [name, ..] -> {
            io.println(name <> ": command not found")
            Continue
        }
        [] -> Continue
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
