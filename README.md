# k-text-case

K0026 · 大小写折叠 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Unicode 16.0.0 默认完整大小写折叠及 Turkic 特例，表内含 CaseFolding.txt 的 1557 个 C 与 F 映射。输出每个标量对应的输入字节起点，错误返回首个非法序列起点且不追加。不执行规范化或语言上下文大小写转换。

## 使用与验证

在消费项目运行 `k add kense-labs/k-text-case` 和 `k lock`，然后在源码中使用 `import text_case;`。

[实现](text_case.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

拉丁字母、扩展折叠、汉字、两种 I、希腊字母、组合标记和两种非法字节共九项，两两组合及两种模式。以独立映射表核对输出、位置和错误偏移。补充平面、截断与空串见端到端，未穷举全部 Unicode 映射。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
