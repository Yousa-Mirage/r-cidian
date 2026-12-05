# dictionary methods expose stable summaries

    Code
      print(dictionary)
    Output
      <summary.cidian_dictionary>
      Format: SCEL 
      Name: 象棋【官方推荐】
      Category: 象棋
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

