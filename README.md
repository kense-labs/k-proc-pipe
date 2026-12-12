# k-proc-pipe

K0126 · 多级命令管道 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按顺序启动多个命令，完整缓冲各阶段 stdout 并作为下一阶段输入，所有阶段共用双流字节预算和超时时间。仅成功时追加最终输出，保留已收集的错误流和已启动阶段的退出记录。空初始输入继承 stdin，空中间输入明确报错。不是并发流式管道，无法回滚子进程外部副作用。

## 使用与验证

在消费项目运行 `k add kense-labs/k-proc-pipe` 和 `k lock`，然后在源码中使用 `import proc_pipe;`。

[实现](proc_pipe.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

真实 K 子程序组成 1–3 级管道，预算 0–13，按预列各阶段累计成本核对最终输出、已交付错误流、启动次数、关闭标记与失败停止位置。端到端另测二进制输入、空中间结果、异常退出、超时、命令预检和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
