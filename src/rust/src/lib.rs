mod convert;

use cidian_core::Format;
use extendr_api::Result;
use extendr_api::prelude::*;

use convert::dictionary_to_r;

/// List the format identifiers supported by `cidian-rs`.
/// @noRd
#[extendr]
fn supported_formats() -> Vec<&'static str> {
    Format::ALL.into_iter().map(Format::as_str).collect()
}

/// Parse a dictionary file with `cidian-rs` and convert it to R objects.
/// @noRd
#[extendr]
fn parse_cidian(path: &str, format: &str) -> Result<List> {
    let format = format
        .parse::<Format>()
        .map_err(|error| Error::Other(error.to_string()))?;
    dictionary_to_r(cidian_core::parse_file(path, format), format)
}

/// Parse dictionary bytes with `cidian-rs` and convert them to R objects.
/// @noRd
#[extendr]
fn parse_cidian_raw(data: &[u8], format: &str) -> Result<List> {
    let format = format
        .parse::<Format>()
        .map_err(|error| Error::Other(error.to_string()))?;
    dictionary_to_r(cidian_core::parse(data, format), format)
}

extendr_module! {
    mod cidian;
    fn supported_formats;
    fn parse_cidian;
    fn parse_cidian_raw;
}
