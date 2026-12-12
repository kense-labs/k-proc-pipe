import std;
import os;
fn main() {
    var mode = str(""); arg(1, mode);
    if mode[..] == "sleep" { sleep_ms(3000); return; }
    if mode[..] == "empty" { return; }
    if mode[..] == "fail" { write_stderr("bad"); exit(9); }
    var data = str(""); read_stdin(data); write_stdout(data); write_stdout(mode); write_stderr(".");
}
