# AGENTS.md

## What this is

R package **cidian** (v0.1.0): reads Chinese input-method dictionary files into
a common `cidian_dictionary` R object. Supported formats: SCEL (Sogou),
QCEL + QPYD (QQ Pinyin), BDICT + BCD (Baidu). It is a modern replacement for
qinwf/cidian, built to feed custom dictionaries to jiebaRS.

## Layout

- `R/cidian.R` — entire user-facing R API: `read_cidian()`, `write_words()`,
  `cidian_formats()`, `cidian_entries()`, `cidian_metadata()`, S3 methods,
  plus internal `validate_cidian_dictionary()`.
- `src/rust/src/lib.rs` — extendr bridge. Converts `cidian-rs` results into R
  lists/data.frames (`parse_cidian()` is the only exported Rust fn).
- Actual dictionary parsing lives in the external crate **cidian-rs**
  (dependency `cidian-core = { package = "cidian-rs" }` in
  `src/rust/Cargo.toml`); it is vendored under `src/rust/vendor/`.
- `tools/config.R` (run by `configure`) generates `src/Makevars` /
  `src/Makevars.win` from the `.in` templates. Handles CRAN offline flags,
  DEBUG/NOT_CRAN profiles, and webR (wasm32) targets. `tools/msrv.R` enforces
  rustc >= 1.85 (from DESCRIPTION SystemRequirements).
- Tests: testthat edition 3, parallel; binary fixtures in
  `tests/testthat/fixtures/`, snapshot in `tests/testthat/_snaps/`.

## Generated files — never edit by hand

Regenerate via `just doc` instead:

- `R/extendr-wrappers.R` — emitted by `src/rust/document.rs`
  (`cargo run --bin document`) *before* roxygen runs.
- `NAMESPACE`, `man/` — roxygen2.
- `README.md` — built from `README.Rmd` (`devtools::build_readme()`).
- `src/Makevars` / `src/Makevars.win` — configure output, gitignored.

## Commands

Requires R >= 4.2, cargo/rustc >= 1.85 (edition 2024).

```sh
just test         # devtools::test()
just fmt          # air format . + cargo fmt
just lint         # jarl check . + spell check + cargo clippy -D warnings
just build-check  # devtools::check()
just doc          # regenerate extendr wrappers, docs, README
```

CI runs: `air format . --check`, jarl, spelling, `cargo fmt --check`,
clippy, and R-CMD-check across platforms (incl. Windows/macOS).

## Conventions & gotchas

- R code is formatted with **air** (not styler); Rust with `cargo fmt`; clippy
  denies warnings.
- Validate inputs with `rlang::check_*` / `arg_match()`, error with
  `cli::cli_abort()` (use error classes like `cidian_object_error`). Public
  functions use `...` + `rlang::check_dots_empty()`.
- Roxygen markdown mode. Add user-visible changes to `NEWS.md`. Commit style:
  conventional commits (`feat:`, `fix:`, `chore:`).
- Parsing preserves source order exactly — no normalization, sorting, or
  deduplication. Don't add any in this package.
- CRAN builds compile Rust offline against the vendored tarball
  `src/rust/vendor.tar.xz` (+ `vendor-config.toml`). If you change Rust
  dependencies, re-vendor before a CRAN-style check or install will fail
  offline. Empty `NOT_CRAN` env var triggers CRAN flags (`--offline -j 2`);
  non-empty `DEBUG` switches to a debug build.
- Spell-check wordlist: `inst/WORDLIST`. See `cran-comments.md` for the CRAN
  submission context before touching packaging/install scripts.
