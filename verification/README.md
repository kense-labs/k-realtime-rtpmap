# 有限域契约验证

- 实现提交 `8336a2ee52e34a725d7127c14cfed75e3a5f7f20`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 4566 a=rtpmap 有效载荷映射解析（<pt> <codec>/<clock>[/<ch>]）：校验动态载荷类型 96..127、时钟率与声道数。
- [独立判据及枚举](model.k) 生成 8 个观察值，期望为真的有 4 个，为假的有 4 个。
- 输入边界为静态/动态 PT 编号、合法与非法时钟率（8000/48000/90000）、声道数及格式错误组合。
- 契约文件 SHA-256 为 `46ce3d2df85466ecbb9e4eb3a8adbf60d97c9ad7cebdae8cfbed890fcf02fa7d`。

## 结果

```text
states: 15 generated, 8 distinct, 0 left on queue, depth 2
actions (times enabled): Done=7 Evaluate=7
VERDICT: PASS
states: 17 generated, 9 distinct, 0 left on queue, depth 2
actions (times enabled): Done=8 Evaluate=8
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `pt < 0 || pt > 127` 改为 `pt < 0 || pt > 128` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
