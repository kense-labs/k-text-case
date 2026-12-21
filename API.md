# 大小写折叠接口草案

建议导入名为 `text_case`。以下为讨论用伪签名，未承诺 K ABI。

```text
fold_case(src, turkic, out, origins) -> i64
fold_str(src, turkic, out) -> i64
eq_ignore_case(a, b, turkic) -> bool
to_ascii_lower(src, out)
to_ascii_upper(src, out)
case_diagnostic(offset) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文本与字符偏移，首个夹具使用「为大小写折叠构造最小有效文本与字符偏移，调用 fold_case。对照组覆盖ASCII、汉字、组合音标与空串」 |
| 成功 | 返回文本结果与位置映射，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。无效序列返回首个错误的字节位置 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
