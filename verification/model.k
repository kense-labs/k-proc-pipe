import std;
import proc_pipe from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let a = "k\x00run\x00tests/child.k\x00--\x00A\x00\x00"; let b = "k\x00run\x00tests/child.k\x00--\x00B\x00\x00";
    let chain = [a, b, a]; let expected = ["!xA", "!xAB", "!xABA"]; let costs = [3, 7, 12]; var k = 0;
    for i in 3 { for cap in 14 {
        var s: proc_pipe::Stage[>..] = []; var out = str("!"); var err = str("");
        let rc = proc_pipe::pipe_commands(chain[0..i + 1], "x", cap, 10000, out, err, s);
        let want = cap >= costs[i]; var delivered = 0; for j in i + 1 { if cap >= costs[j] { delivered += 1; } }
        let runs = if want { i + 1 } else { delivered + 1 };
        var ok = s.len == runs && err[..] == "..."[0..delivered] && proc_pipe::pipeline_valid(chain[0..i + 1]);
        if want { ok = ok && proc_pipe::all_succeeded(s[..]) && proc_pipe::total_stderr_bytes(s[..]) == delivered; }
        for j in s.len { if !s[j].closed || (j < delivered && (s[j].stdout_bytes != j + 2 || s[j].stderr_bytes != 1 || s[j].status != 0)) { ok = false; } }
        law(k, want, rc == 0, ok && (if want { out[..] == expected[i] } else { out[..] == "!" && rc == 2 })); k += 1;
    } }
}
