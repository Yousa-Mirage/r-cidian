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

fn dictionary_to_r(
    dictionary: cidian_core::Result<cidian_core::Dictionary>,
    format: &str,
) -> Result<List> {
    let dictionary = dictionary.map_err(|error| Error::Other(error.to_string()))?;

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

// Build the data frame directly.
fn entries_to_r(entries: Vec<cidian_core::Entry>) -> Result<List> {
    let entry_len = entries.len();
    let row_count = i32::try_from(entry_len)
        .map_err(|_| Error::Other("too many entries for an R data frame".to_owned()))?;

    let mut words = Vec::with_capacity(entry_len);
    let mut codes = Vec::<Robj>::with_capacity(entry_len);
    let mut weights = Vec::with_capacity(entry_len);

    for entry in entries {
        words.push(entry.word);
        codes.push(entry.code.into());
        weights.push(entry.weight);
    }

    let mut codes = List::from_values(codes);
    codes.set_class(["AsIs"])?;

    let row_names: Robj = if row_count == 0 {
        Integers::new(0).into()
    } else {
        Integers::from_values([Rint::na(), Rint::from(-row_count)]).into()
    };

    let mut data_frame = list!(word = words, code = codes, weight = weights);
    data_frame.set_class(["data.frame"])?;
    data_frame.set_attrib(row_names_symbol(), row_names)?;
    Ok(data_frame)
}

extendr_module! {
    mod cidian;
    fn parse_cidian;
    fn parse_cidian_raw;
}
