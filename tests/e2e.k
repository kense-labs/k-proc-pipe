import std;
import proc_pipe from "..";
fn main() {
    let a = "k\x00run\x00tests/child.k\x00--\x00A\x00\x00"; let b = "k\x00run\x00tests/child.k\x00--\x00B\x00\x00";
    let cmds = [a, b, a]; var out = str(""); var err = str(""); var s: proc_pipe::Stage[>..] = [];
    assert(proc_pipe::command_valid(a) && !proc_pipe::command_valid("bad"));
    assert(proc_pipe::pipeline_valid(cmds[..]));
    assert(proc_pipe::pipe_commands(cmds[..], "K\x00", 15, 10000, out, err, s) == 0 && out[..] == "K\x00ABA" && err[..] == "..." && s.len == 3);
    assert(proc_pipe::all_succeeded(s[..]) && proc_pipe::total_stderr_bytes(s[..]) == 3 && proc_pipe::total_stdout_bytes(s[..]) == 12);
    let fail = [a, "k\x00run\x00tests/child.k\x00--\x00fail\x00\x00", b];
    assert(proc_pipe::pipe_commands(fail[..], "x", 99, 10000, out, err, s) == 5 && out[..] == "K\x00ABA" && err[..] == "....bad" && s.len == 5 && s[4].status == 9);
    assert(!proc_pipe::all_succeeded(s[..]));
    let slow = ["k\x00run\x00tests/child.k\x00--\x00sleep\x00\x00"];
    assert(proc_pipe::pipe_commands(slow[..], "x", 99, 40, out, err, s) == 3 && s.len == 6);
    let empty = ["k\x00run\x00tests/child.k\x00--\x00empty\x00\x00", a];
    assert(proc_pipe::pipe_commands(empty[..], "x", 99, 10000, out, err, s) == 6 && s.len == 7);
    let bad = [a, "bad"]; assert(!proc_pipe::pipeline_valid(bad[..]));
    assert(proc_pipe::pipe_diagnostic(proc_pipe::pipe_commands(bad[..], "x", 99, 10000, out, err, s)) == "invalid command or option" && s.len == 7);
    var replay = str(""); assert(proc_pipe::pipe_commands(cmds[..], "K\x00", 15, 10000, replay, err, s) == 0 && replay[..] == out[..]);
    for item in s { assert(item.closed); } print("E2E OK");
}
