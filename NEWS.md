# cidian 0.1.0

- `read_cidian()` now reads SCEL, QCEL, QPYD, BDICT, and BCD files into a common `cidian_dictionary`
  object (initial implementation).
- Added `cidian_formats()`, `cidian_entries()`, `cidian_metadata()`, and S3 methods for printing,
  summarizing, and converting dictionaries (initial implementation).
- Added `write_words()` to export dictionary words to a text file, one per line, for use as a custom
  dictionary by `jiebaRS` and similar tools.
