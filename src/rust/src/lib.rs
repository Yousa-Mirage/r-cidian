use extendr_api::Result;
use extendr_api::prelude::*;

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
    }
    .map_err(|error| Error::Other(error.to_string()))?;

    Ok(list!(
        metadata = metadata_to_r(dictionary.metadata),
        entries = entries_to_r(dictionary.entries)?,
        format = format
    ))
}

fn metadata_to_r(metadata: cidian_core::Metadata) -> List {
    let extra = List::from_pairs(
        metadata
            .extra
            .into_iter()
            .map(|(key, value)| (key, value.into()))
            .collect::<Vec<_>>(),
    );

    list!(
        name = Nullable::from(metadata.name),
        category = Nullable::from(metadata.category),
        description = Nullable::from(metadata.description),
        extra = extra
    )
}

fn entries_to_r(entries: Vec<cidian_core::Entry>) -> Result<Robj> {
    let entry_len = entries.len();

    let mut words = Vec::with_capacity(entry_len);
    let mut codes = Vec::<Robj>::with_capacity(entry_len);
    let mut weights = Vec::with_capacity(entry_len);

    for entry in entries {
        words.push(entry.word);
        codes.push(entry.code.into());
        weights.push(entry.weight);
    }

    let codes = call!("I", List::from_values(codes))?;
    call!("data.frame", word = words, code = codes, weight = weights)
}

extendr_module! {
    mod cidian;
    fn parse_cidian;
}
