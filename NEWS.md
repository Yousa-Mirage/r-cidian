# cidian 0.1.0

- `read_cidian()` 现在可以将 SCEL、QCEL、QPYD、BDICT 和 BCD 文件读入统一的 `cidian_dictionary`
  对象（初始实现）。
- 新增 `cidian_formats()`、`cidian_entries()`、`cidian_metadata()`， 以及用于打印、摘要和转换词典的 S3
  方法（初始实现）。
- 新增 `write_words()`，把词典中的词语每行一个导出到文本文件， 可用作 `jiebaRS` 等工具的自定义词典。
