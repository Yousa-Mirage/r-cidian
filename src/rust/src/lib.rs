mod convert;

use extendr_api::Result;
use extendr_api::prelude::*;

use convert::dictionary_to_r;

/// Parse a dictionary file with `cidian-rs` and convert it to R objects.
/// @noRd
#[extendr]
fn parse_cidian(path: &str, format: &str) -> Result<List> {
    let dictionary = match format {
        "scel" => cidian_core::scel::parse_file(path),
        "qcel" => cidian_core::qcel::parse_file(path),
        "qpyd" => cidian_core::qpyd::parse_file(path),
        "bdict" => cidian_core::bdict::parse_file(path),
        "bcd" => cidian_core::bcd::parse_file(path),
        _ => {
            return Err(Error::Other(format!(
                "unsupported dictionary format `{format}`"
            )));
        }
    };

    dictionary_to_r(dictionary, format)
}

/// Parse dictionary bytes with `cidian-rs` and convert them to R objects.
/// @noRd
#[extendr]
fn parse_cidian_raw(data: &[u8], format: &str) -> Result<List> {
    let dictionary = match format {
        "scel" => cidian_core::scel::parse(data),
        "qcel" => cidian_core::qcel::parse(data),
        "qpyd" => cidian_core::qpyd::parse(data),
        "bdict" => cidian_core::bdict::parse(data),
        "bcd" => cidian_core::bcd::parse(data),
        _ => {
            return Err(Error::Other(format!(
                "unsupported dictionary format `{format}`"
            )));
        }
    };

    dictionary_to_r(dictionary, format)
}

extendr_module! {
    mod cidian;
    fn parse_cidian;
    fn parse_cidian_raw;
}
