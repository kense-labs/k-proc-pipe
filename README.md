# k-proc-pipe

K0126 · 多级命令管道 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按顺序启动多个命令，完整缓冲各阶段 stdout 并作为下一阶段输入，所有阶段共用双流字节预算和超时时间。仅成功时追加最终输出，保留已收集的错误流和已启动阶段的退出记录。空初始输入继承 stdin，空中间输入明确报错。不是并发流式管道，无法回滚子进程外部副作用。

## 架构与安装

根门面 [`proc_pipe.k`](proc_pipe.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_pipe;`：

```sh
k add kense-labs/k-proc-pipe --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_pipe.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：真实 K 子程序组成 1–3 级管道，预算 0–13，按预列各阶段累计成本核对最终输出、已交付错误流、启动次数、关闭标记与失败停止位置。端到端另测二进制输入、空中间结果、异常退出、超时、命令预检和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
