# 有限域契约验证

- 实现提交 `a390be02669b33aa01a97a360d4ba2da1ea928b7`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Unicode 16.0.0 默认完整大小写折叠及 Turkic 特例，表内含 CaseFolding.txt 的 1557 个 C 与 F 映射。输出每个标量对应的输入字节起点，错误返回首个非法序列起点且不追加。不执行规范化或语言上下文大小写转换。
- [独立判据及枚举](model.k) 生成 162 个观察值，期望为真的有 98 个，为假的有 64 个。
- 输入边界为拉丁字母、扩展折叠、汉字、两种 I、希腊字母、组合标记和两种非法字节共九项，两两组合及两种模式。以独立映射表核对输出、位置和错误偏移。补充平面、截断与空串见端到端，未穷举全部 Unicode 映射。
- 契约文件 SHA-256 为 `781e320053a194ab47b3bbbb9185a4b77458abaebf9173bac0878016c2b0c2e8`。

## 结果

```text
states: 323 generated, 162 distinct, 0 left on queue, depth 2
actions (times enabled): Done=161 Evaluate=161
VERDICT: PASS
states: 325 generated, 163 distinct, 0 left on queue, depth 2
actions (times enabled): Done=162 Evaluate=162
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if turkic &&` 改为 `if !turkic &&` 后，第 6 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
