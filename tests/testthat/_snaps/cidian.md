# load_cidian() gives actionable errors

    Code
      load_cidian("computer.qcel", format = "qcel")
    Condition
      Error in `load_cidian()`:
      ! `data` must be a raw vector, not a string.
    Code
      load_cidian(data)
    Condition
      Error in `load_cidian()`:
      ! `format` is absent but must be supplied.
    Code
      load_cidian(data, format = "unknown")
    Condition
      Error in `load_cidian()`:
      ! `format` must be one of "scel", "qcel", "qpyd", "bdict", or "bcd", not "unknown".
    Code
      load_cidian(data, format = "qcel")
    Condition
      Error in `load_cidian()`:
      ! Failed to parse dictionary file.
      x invalid QCEL magic: found [01, 02, 03, 04]

# dictionary methods expose stable summaries

    Code
      print(dictionary)
    Output
      <summary.cidian_dictionary>
      Format: SCEL 
      Name: 象棋【官方推荐】
      Category: 象棋
      Description: 官方推荐，词库来源于网友上传！
      Entries: 1,772 
      Weighted entries: 1,772 

# format and path validation gives actionable errors

    Code
      read_cidian(test_path("fixtures", "computer.qcel"), format = "unknown")
    Condition
      Error in `read_cidian()`:
      ! `format` must be one of "scel", "qcel", "qpyd", "bdict", or "bcd", not "unknown".

# parser errors are reported once

    Code
      read_cidian(test_path("fixtures", "game.bdict"), format = "scel")
    Condition
      Error in `read_cidian()`:
      ! Failed to parse dictionary file.
      x invalid SCEL magic: found [62, 69, 70, 74]

# an uninferable format asks for an explicit format

    Code
      read_cidian("dictionary.txt")
    Condition
      Error in `read_cidian()`:
      ! Cannot infer the dictionary format from 'dictionary.txt'.
      x Unsupported file extension "txt".
      i Supply `format`, one of "scel", "qcel", "qpyd", "bdict", or "bcd".

---

    Code
      read_cidian("dictionary", format = NULL)
    Condition
      Error in `read_cidian()`:
      ! Cannot infer the dictionary format from 'dictionary'.
      x The file has no extension.
      i Supply `format`, one of "scel", "qcel", "qpyd", "bdict", or "bcd".

