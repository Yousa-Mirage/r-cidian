test_that("the supported format list is stable", {
  expect_identical(
    cidian_formats(),
    c("scel", "qcel", "qpyd", "bdict", "bcd")
  )
  expect_identical(eval(formals(read_cidian)$format), cidian_formats())
})

test_that("a QCEL dictionary is converted to the common R model", {
  path <- test_path("fixtures", "computer.qcel")

  dictionary <- read_cidian(path)

  expect_s3_class(dictionary, "cidian_dictionary")
  expect_identical(dictionary$format, "qcel")
  expect_s3_class(dictionary$entries, "data.frame")
  expect_named(
    dictionary$entries,
    c("word", "code", "weight")
  )

  expect_type(dictionary$entries$word, "character")
  expect_type(dictionary$entries$code, "list")
  expect_type(dictionary$entries$weight, "double")

  expect_identical(nrow(dictionary$entries), 9646L)
  expect_length(dictionary$entries$code[[1]], 3L)

  expect_identical(cidian_entries(dictionary), dictionary$entries)
  expect_identical(cidian_metadata(dictionary), dictionary$metadata)
  expect_identical(read_cidian(path, format = NULL)$format, "qcel")
})

test_that("entries match base data.frame() and ignore global masking", {
  path <- test_path("fixtures", "computer.qcel")
  entries <- cidian_entries(read_cidian(path))

  expect_identical(
    entries,
    data.frame(
      word = entries$word,
      code = I(unclass(entries$code)),
      weight = entries$weight
    )
  )

  rlang::local_bindings(
    data.frame = function(...) stop("masked", call. = FALSE),
    .env = globalenv()
  )
  expect_identical(
    cidian_entries(read_cidian(path)),
    entries
  )
})

test_that("load_cidian() parses raw vectors like read_cidian()", {
  path <- test_path("fixtures", "computer.qcel")
  data <- readBin(path, "raw", n = file.size(path))

  expect_identical(
    load_cidian(data, format = ".QCEL"),
    read_cidian(path)
  )
  expect_error(
    load_cidian(data[1:16], format = "qcel"),
    class = "cidian_parse_error"
  )
})

test_that("load_cidian() gives actionable errors", {
  data <- as.raw(1:16)

  expect_snapshot(
    {
      load_cidian("computer.qcel", format = "qcel")
      load_cidian(data)
      load_cidian(data, format = "unknown")
      load_cidian(data, format = "qcel")
    },
    error = TRUE
  )
})

test_that("all supported parser formats can be read", {
  fixtures <- c(
    scel = "xiangqi.scel",
    qcel = "computer.qcel",
    qpyd = "sample.qpyd",
    bdict = "game.bdict",
    bcd = "slang.bdict"
  )

  for (format in names(fixtures)) {
    path <- test_path("fixtures", fixtures[[format]])
    dictionary <- read_cidian(path, format = format)
    expect_identical(dictionary$format, format)
    expect_gt(nrow(dictionary$entries), 0L)
  }
})

test_that("an explicit format overrides the file extension", {
  source <- test_path("fixtures", "computer.qcel")
  target <- tempfile(fileext = ".bin")
  on.exit(unlink(target), add = TRUE)
  expect_true(file.copy(source, target))

  dictionary <- read_cidian(target, format = ".QCEL")
  expect_identical(dictionary$format, "qcel")
})

test_that("dictionary methods expose stable summaries", {
  dictionary <- read_cidian(test_path("fixtures", "xiangqi.scel"))

  expect_snapshot(print(dictionary))
  expect_identical(
    expect_output(print(dictionary)),
    dictionary
  )

  summary <- summary(dictionary)
  expect_s3_class(summary, "summary.cidian_dictionary")
  expect_identical(summary$entries, nrow(dictionary$entries))
})

test_that("as.data.frame() accepts the generic's standard arguments", {
  dictionary <- read_cidian(test_path("fixtures", "xiangqi.scel"))
  entries <- cidian_entries(dictionary)
  row_names <- paste0("r", seq_len(nrow(entries)))

  expect_identical(
    as.data.frame(dictionary),
    entries
  )
  expect_identical(
    rownames(as.data.frame(dictionary, row.names = row_names)),
    row_names
  )
  expect_identical(
    nrow(data.frame(dictionary)),
    nrow(entries)
  )
  expect_identical(
    data.frame(dictionary)$word,
    entries$word
  )
})

test_that("format and path validation gives actionable errors", {
  extensionless <- tempfile()
  on.exit(unlink(extensionless), add = TRUE)
  expect_true(file.create(extensionless))

  expect_error(read_cidian(extensionless), "has no extension")
  expect_error(read_cidian("missing.qcel"))
  expect_error(cidian_entries(list()))
  expect_error(read_cidian(NA_character_))

  expect_snapshot(
    read_cidian(test_path("fixtures", "computer.qcel"), format = "unknown"),
    error = TRUE
  )
})

test_that("parser errors are reported once", {
  expect_snapshot(
    read_cidian(test_path("fixtures", "game.bdict"), format = "scel"),
    error = TRUE
  )
})

test_that("the format is inferred from the extension case-insensitively", {
  target <- tempfile(fileext = ".QCEL")
  on.exit(unlink(target), add = TRUE)
  file.copy(test_path("fixtures", "computer.qcel"), target)

  expect_identical(read_cidian(target)$format, "qcel")
  expect_identical(read_cidian(target, format = NULL)$format, "qcel")
})

test_that("an uninferable format asks for an explicit format", {
  directory <- tempfile()
  expect_true(dir.create(directory))

  old <- setwd(directory)
  on.exit(
    {
      setwd(old)
      unlink(directory, recursive = TRUE)
    },
    add = TRUE
  )
  expect_true(all(file.create(c("dictionary.txt", "dictionary"))))

  expect_snapshot(
    read_cidian("dictionary.txt"),
    error = TRUE
  )
  expect_snapshot(
    read_cidian("dictionary", format = NULL),
    error = TRUE
  )
})

test_that("read errors carry condition classes", {
  expect_error(
    read_cidian("missing.qcel"),
    class = "cidian_file_error"
  )
  expect_error(
    read_cidian(test_path("fixtures", "game.bdict"), format = "scel"),
    class = "cidian_parse_error"
  )
})

test_that("write_words() writes one word per line", {
  dictionary <- read_cidian(test_path("fixtures", "xiangqi.scel"))
  target <- tempfile()
  on.exit(unlink(target), add = TRUE)

  expect_identical(write_words(dictionary, target), target)
  words <- readLines(target, encoding = "UTF-8")
  expect_identical(words, dictionary$entries$word)

  bytes <- readBin(target, "raw", n = file.size(target))
  expect_false(as.raw(0x0d) %in% bytes)
})

test_that("write_words() asks before overwriting", {
  dictionary <- read_cidian(test_path("fixtures", "xiangqi.scel"))
  target <- tempfile()
  on.exit(unlink(target), add = TRUE)
  writeLines("old", target)

  # Answering no aborts without touching the file
  local_mocked_bindings(askYesNo = function(...) FALSE, .package = "utils")
  expect_error(write_words(dictionary, target))

  # Answering yes overwrites
  local_mocked_bindings(askYesNo = function(...) TRUE, .package = "utils")
  write_words(dictionary, target)
  expect_identical(
    readLines(target, encoding = "UTF-8"),
    dictionary$entries$word
  )
})

test_that("write_words() overwrite argument is honoured", {
  dictionary <- read_cidian(test_path("fixtures", "xiangqi.scel"))
  target <- tempfile()
  on.exit(unlink(target), add = TRUE)
  writeLines("old", target)

  expect_error(write_words(dictionary, target, overwrite = FALSE))
  write_words(dictionary, target, overwrite = TRUE)
  expect_identical(
    readLines(target, encoding = "UTF-8"),
    dictionary$entries$word
  )
})
