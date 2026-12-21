# 多级命令管道接口

导入名为 `proc_pipe`。

## 公开类型与函数

- `struct Stage { status: i32, closed: bool, stdout_bytes: i64, stderr_bytes: i64 }`
- `pipe_diagnostic(rc: i64) -> const u8[:]` — 将返回码映射为错误诊断描述。
- `command_valid(cmd: const u8[:]) -> bool` — 校验双 NUL 结尾的命令参数缓冲区。
- `pipeline_valid(commands: const u8[:][:]) -> bool` — 校验管道命令列表非空且每级命令格式合法。
- `total_stdout_bytes(stages: const Stage[:]) -> i64` — 汇总各阶段标准输出字节数。
- `total_stderr_bytes(stages: const Stage[:]) -> i64` — 汇总各阶段标准错误字节数。
- `all_succeeded(stages: const Stage[:]) -> bool` — 判断所有阶段是否均已关闭且退出码为 0。
- `pipe_commands(commands: const u8[:][:], input: const u8[:], limit: i64, timeout_ms: i64, out: u8[>..]&, err: u8[>..]&, stages: Stage[>..]&) -> i64` — 顺序执行多级命令管道，共享输出字节预算与超时限制。

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为多级命令管道构造最小有效进程描述与事件，调用 pipe_commands。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
