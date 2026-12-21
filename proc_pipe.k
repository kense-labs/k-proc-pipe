namespace proc_pipe;
import std;
import os;
import .internal.proc_capture;

struct Stage { status: i32, closed: bool, stdout_bytes: i64, stderr_bytes: i64 }

inline fn pipe_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid command or option"; }
    if rc == 2 { return "output limit"; }
    if rc == 3 { return "timeout"; }
    if rc == 4 { return "process I/O"; }
    if rc == 5 { return "stage failed"; }
    return "empty intermediate input";
}

inline fn command_valid(cmd: const u8[:]) -> bool {
    if cmd.len < 3 || cmd[0] == 0 || cmd[cmd.len - 1] != 0 || cmd[cmd.len - 2] != 0 { return false; }
    for j in 1..cmd.len - 1 { if cmd[j - 1] == 0 && cmd[j] == 0 { return false; } }
    return true;
}

inline fn pipeline_valid(commands: const u8[:][:]) -> bool {
    if commands.len == 0 { return false; }
    for cmd in commands { if !command_valid(cmd) { return false; } }
    return true;
}

inline fn total_stdout_bytes(stages: const Stage[:]) -> i64 {
    var total: i64 = 0;
    for s in stages { total += s.stdout_bytes; }
    return total;
}

inline fn total_stderr_bytes(stages: const Stage[:]) -> i64 {
    var total: i64 = 0;
    for s in stages { total += s.stderr_bytes; }
    return total;
}

inline fn all_succeeded(stages: const Stage[:]) -> bool {
    if stages.len == 0 { return false; }
    for s in stages { if s.status != 0 || !s.closed { return false; } }
    return true;
}

// Each stage is a double-NUL-terminated argv. Buffer stdout before starting the next child.
// A shared budget counts all bytes read from both streams of all stages.
inline fn pipe_commands(commands: const u8[:][:], input: const u8[:], limit: i64, timeout_ms: i64, out: u8[>..]&, err: u8[>..]&, stages: Stage[>..]&) -> i64 {
    if limit < 0 || timeout_ms <= 0 || !pipeline_valid(commands) { return 1; }
    let begin = clock_ns(); var remaining = limit; var data = str(input);
    for i in commands.len {
        if i > 0 && data.len == 0 { return 6; }
        if (clock_ns() - begin) / 1000000 >= timeout_ms { return 3; }
        var child = proc_capture::Child { .. }; if !proc_capture::start(commands[i], data, child) { return 4; }
        let time_left = timeout_ms - (clock_ns() - begin) / 1000000;
        var next = str(""); var errors = str("");
        let rc = proc_capture::collect_output(child, remaining, if time_left > 0 { time_left } else { 1 }, next, errors);
        stages.push(Stage { status: child.status, closed: child.closed, stdout_bytes: next.len, stderr_bytes: errors.len });
        if time_left <= 0 { return 3; } if rc != 0 { return rc; }
        err.append(errors); if child.status != 0 { return 5; }
        remaining -= next.len + errors.len;
        data.clear(); data.append(next);
    }
    out.append(data); return 0;
}
