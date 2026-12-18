test_that("tib_chr_date works (#394)", {
  expect_equal(
    tib_chr_date("a"),
    .tib_scalar_impl(
      "a",
      .ptype = vctrs::new_date(),
      .ptype_inner = character(),
      .format = c(
        "%Y-%m-%d",
        "%Y/%m/%d",
        "%Y-%m-%d %H:%M:%S",
        "%Y/%m/%d %H:%M:%S"
      ),
      .transform = ~ stbl::to_date(.x, accepted_datetime_formats = .format),
      .class = "tib_scalar_chr_date"
    ),
    ignore_function_env = TRUE
  )

  expect_equal(
    tib_chr_date_vec("a"),
    .tib_vector_impl(
      "a",
      .ptype = vctrs::new_date(),
      .ptype_inner = character(),
      .format = c(
        "%Y-%m-%d",
        "%Y/%m/%d",
        "%Y-%m-%d %H:%M:%S",
        "%Y/%m/%d %H:%M:%S"
      ),
      .elt_transform = ~ stbl::to_date(.x, accepted_datetime_formats = .format),
      .class = "tib_vector_chr_date"
    ),
    ignore_function_env = TRUE
  )
})

test_that("tib_chr_date() parses the default formats (#394)", {
  spec <- tspec_df(tib_chr_date("d"))
  expected <- tibble::tibble(d = as.Date(c("2020-01-02", NA)))
  for (x in c(
    "2020-01-02",
    "2020/01/02",
    "2020-01-02 10:11:12",
    "2020/01/02 10:11:12"
  )) {
    expect_equal(tibblify(list(list(d = x), list(d = NA)), spec), expected)
  }
})

test_that("tib_chr_date() respects a custom .format (#394)", {
  spec <- tspec_df(tib_chr_date("d", .format = "%d/%m/%Y"))
  expect_equal(
    tibblify(list(list(d = "20/01/2020")), spec),
    tibble::tibble(d = as.Date("2020-01-20"))
  )
  expect_error(
    tibblify(list(list(d = "2020-01-20")), spec),
    class = "tibblify-error-parse-transform"
  )
})

test_that("tib_chr_date() errors on unparseable dates (#394)", {
  spec <- tspec_df(tib_chr_date("d"))
  expect_error(
    tibblify(list(list(d = "garbage")), spec),
    class = "tibblify-error-parse-transform"
  )
  expect_error(
    tibblify(list(list(d = "2020-13-01")), spec),
    class = "tibblify-error-parse-transform"
  )
  expect_error(
    tibblify(list(list(d = "")), spec),
    class = "tibblify-error-parse-transform"
  )
})

test_that("tib_chr_date_vec() parses and validates dates (#394)", {
  spec <- tspec_df(tib_chr_date_vec("d"))
  expect_equal(
    tibblify(list(list(d = c("2020/01/02", "2020/01/03"))), spec)$d[[1]],
    as.Date(c("2020-01-02", "2020-01-03"))
  )
  expect_error(
    tibblify(list(list(d = c("2020-01-02", "garbage"))), spec),
    class = "tibblify-error-parse-transform"
  )
})

test_that("tib_chr_date_vec() respects .format and .input_form (#394)", {
  expect_equal(
    tibblify(
      list(list(d = c("20/01/2020", "21/01/2020"))),
      tspec_df(tib_chr_date_vec("d", .format = "%d/%m/%Y"))
    )$d[[1]],
    as.Date(c("2020-01-20", "2020-01-21"))
  )
  expect_equal(
    tibblify(
      list(list(d = list("2020-01-02 10:11:12", "2020-01-03 01:02:03"))),
      tspec_df(tib_chr_date_vec("d", .input_form = "scalar_list"))
    )$d[[1]],
    as.Date(c("2020-01-02", "2020-01-03"))
  )
})

test_that("tib_*() and tib_*_vec() return the expected objects", {
  expect_type(tib_lgl("x")$ptype, "logical")
  expect_type(tib_lgl_vec("x")$ptype, "logical")
  expect_type(tib_int("x")$ptype, "integer")
  expect_type(tib_int_vec("x")$ptype, "integer")
  expect_type(tib_dbl("x")$ptype, "double")
  expect_type(tib_dbl_vec("x")$ptype, "double")
  expect_type(tib_chr("x")$ptype, "character")
  expect_type(tib_chr_vec("x")$ptype, "character")
  expect_s3_class(tib_date("x")$ptype, "Date")
  expect_s3_class(tib_date_vec("x")$ptype, "Date")
})
