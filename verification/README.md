# 有限域契约验证

- 实现提交 `40bb256a6203fbf6d32337fbb3e555c0279fc318`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按顺序启动多个命令，完整缓冲各阶段 stdout 并作为下一阶段输入，所有阶段共用双流字节预算和超时时间。仅成功时追加最终输出，保留已收集的错误流和已启动阶段的退出记录。空初始输入继承 stdin，空中间输入明确报错。不是并发流式管道，无法回滚子进程外部副作用。
- [独立判据及枚举](model.k) 生成 42 个观察值，期望为真的有 20 个，为假的有 22 个。
- 输入边界为真实 K 子程序组成 1–3 级管道，预算 0–13，按预列各阶段累计成本核对最终输出、已交付错误流、启动次数、关闭标记与失败停止位置。端到端另测二进制输入、空中间结果、异常退出、超时、命令预检和重放。
- 契约文件 SHA-256 为 `d198838f299c24a0f2c7ff35bf20bf7f92cc71f5ee461d4988d7699295436c94`。

## 结果

```text
states: 83 generated, 42 distinct, 0 left on queue, depth 2
actions (times enabled): Done=41 Evaluate=41
VERDICT: PASS
states: 85 generated, 43 distinct, 0 left on queue, depth 2
actions (times enabled): Done=42 Evaluate=42
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `remaining -= next.len + errors.len` 改为 `remaining -= next.len` 后，第 20 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
