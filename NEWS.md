# cidian (development version)

- 底层解析库 cidian-rs 升级到 0.2.0，解析速度明显提升。
- QPYD 词条编码为空时，`code` 现在是空字符向量，而不是包含一个空字符串的向量。
- `as.data.frame()` 方法现在接受 `row.names`、`optional` 等标准参数，因此 `data.frame(x)` 可以正常工作。
- `read_cidian()` 不再因用户在全局环境中定义了 `data.frame` 或 `I` 而失败。
- `read_cidian()` 解析失败时的错误信息不再重复显示两次。
- `print()` 方法现在按照 R 的惯例不可见地返回 `x`，而不是摘要对象。
- `read_cidian()` 的错误现在带有类型信息：文件不存在时为 `cidian_file_error`，解析失败时为
  `cidian_parse_error`。
- 未提供 `format` 且无法从扩展名推断格式时，`read_cidian()` 会给出更明确的错误提示。
- 打印词典摘要时会显示词库描述。
- 新增 `load_cidian()`，可直接从 raw 向量解析词库。

# cidian 0.1.0

- `read_cidian()` 现在可以将 SCEL、QCEL、QPYD、BDICT 和 BCD 文件读入统一的 `cidian_dictionary`
  对象（初始实现）。
- 新增 `cidian_formats()`、`cidian_entries()`、`cidian_metadata()`， 以及用于打印、摘要和转换词典的 S3
  方法（初始实现）。
- 新增 `write_words()`，把词典中的词语每行一个导出到文本文件， 可用作 `jiebaRS` 等工具的自定义词典。
