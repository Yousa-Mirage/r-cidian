alias doc := document
alias fmt := format

# List available recipes (default action)
default:
    @just --list

# Run the test suite
test:
    Rscript -e 'devtools::test()'

# Run `devtools::document()`, after regenerating the extendr wrappers
document:
    cd src && cargo run --quiet --manifest-path rust/Cargo.toml --bin document
    Rscript -e 'devtools::document()'
    Rscript -e 'devtools::build_readme()'

# Format R and Rust sources
format:
    r-air format .
    cargo fmt --manifest-path src/rust/Cargo.toml

# Run Jarl check, spell check and cargo clippy
check:
    jarl check .
    Rscript -e "devtools::spell_check()"
    cargo clippy --manifest-path src/rust/Cargo.toml -- -D warnings

build-check:
    Rscript -e "devtools::check()"
