# 有限域契约验证

- 实现提交 `7f436308eae8d80a4471e6e9f511565f83272464`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Unicode 16.0.0 默认完整大小写折叠及 Turkic 特例，表内含 CaseFolding.txt 的 1557 个 C 与 F 映射。输出每个标量对应的输入字节起点，错误返回首个非法序列起点且不追加。不执行规范化或语言上下文大小写转换。
- [独立判据及枚举](model.k) 生成 164 个观察值，期望为真的有 100 个，为假的有 64 个。
- 输入边界为拉丁字母、扩展折叠、汉字、两种 I、希腊字母、组合标记和两种非法字节共九项，两两组合及两种模式。以独立映射表核对输出、位置和错误偏移。补充平面、截断与空串见端到端，未穷举全部 Unicode 映射。
- 契约文件 SHA-256 为 `7f494f5258d218d963714a1215cf5bda5f2b1eec7f645f80734400a04d45371a`。

## 结果

```text
states: 327 generated, 164 distinct, 0 left on queue, depth 2
actions (times enabled): Done=163 Evaluate=163
VERDICT: PASS
states: 329 generated, 165 distinct, 0 left on queue, depth 2
actions (times enabled): Done=164 Evaluate=164
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if turkic && (cp == 73 || cp == 304) { push_utf8(out, if cp == 73 { 305 } else { 105 }); origins.push(offset); }` 改为 `        if !turkic && (cp == 73 || cp == 304) { push_utf8(out, if cp == 73 { 305 } else { 105 }); origins.push(offset); }` 后，第 6 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
