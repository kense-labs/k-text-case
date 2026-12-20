# k-text-case

K0026 · 大小写折叠 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Unicode 16.0.0 默认完整大小写折叠及 Turkic 特例，表内含 CaseFolding.txt 的 1557 个 C 与 F 映射。输出每个标量对应的输入字节起点，错误返回首个非法序列起点且不追加。不执行规范化或语言上下文大小写转换。

## 架构与安装

根门面 [`text_case.k`](text_case.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_case;`：

```sh
k add kense-labs/k-text-case --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_case.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：拉丁字母、扩展折叠、汉字、两种 I、希腊字母、组合标记和两种非法字节共九项，两两组合及两种模式。以独立映射表核对输出、位置和错误偏移。补充平面、截断与空串见端到端，未穷举全部 Unicode 映射。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
