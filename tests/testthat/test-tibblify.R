test_that("tibblify spec argument is checked", {
  stbl::expect_pkg_error_classes(
    tibblify(list(), "x"),
    "tibblify",
    "tspec",
    "non_tspec"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(), tib_int("x")),
    "tibblify",
    "tspec",
    "non_tspec"
  )
})

test_that("tibblify guesses spec by default", {
  expect_equal(
    tibblify(
      list(
        list(a = 1L),
        list(a = 2L)
      )
    ),
    tibble(a = 1:2)
  )
})

test_that("tibblify checks object names", {
  spec <- tspec_object(x = tib_int("x", .required = FALSE))

  # no names
  stbl::expect_pkg_error_classes(
    tibblify(list(1, 2), spec),
    "tibblify",
    "parse",
    "names_is_null"
  )

  # partial names
  stbl::expect_pkg_error_classes(
    tibblify(list(x = 1, 2), spec),
    "tibblify",
    "parse",
    "empty_name"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(1, x = 2), spec),
    "tibblify",
    "parse",
    "empty_name"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(z = 1, y = 2, 3, a = 4), spec),
    "tibblify",
    "parse",
    "empty_name"
  )

  # `NA` name
  stbl::expect_pkg_error_classes(
    tibblify(rlang::set_names(list(1, 2), c("x", NA)), spec),
    "tibblify",
    "parse",
    "empty_name"
  )

  # duplicate name
  stbl::expect_pkg_error_classes(
    tibblify(list(x = 1, x = 2), spec),
    "tibblify",
    "parse",
    "duplicate_name"
  )

  spec2 <- tspec_object(
    tib_row("row", tib_int("x"), .required = FALSE)
  )

  # no names
  stbl::expect_pkg_error_classes(
    tibblify(list(row = list(1, 2)), spec2),
    "tibblify",
    "parse",
    "names_is_null"
  )

  # partial names
  stbl::expect_pkg_error_classes(
    tibblify(list(row = list(x = 1, 2)), spec2),
    "tibblify",
    "parse",
    "empty_name"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(row = list(1, x = 2)), spec2),
    "tibblify",
    "parse",
    "empty_name"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(row = list(z = 1, y = 2, 3, a = 4)), spec2),
    "tibblify",
    "parse",
    "empty_name"
  )

  # `NA` name
  stbl::expect_pkg_error_classes(
    tibblify(
      list(row = rlang::set_names(list(1, 2), c("x", NA))),
      spec2
    ),
    "tibblify",
    "parse",
    "empty_name"
  )

  # duplicate name
  stbl::expect_pkg_error_classes(
    tibblify(list(row = list(x = 1, x = 2)), spec2),
    "tibblify",
    "parse",
    "duplicate_name"
  )
})

test_that("tibblify errors if required fields are absent", {
  dtt <- vctrs::new_datetime(1)
  stbl::expect_pkg_error_classes(
    tib(list(a = 1), tib_lgl("x")),
    "tibblify",
    "parse",
    "required"
  )
  stbl::expect_pkg_error_classes(
    tib(list(a = 1), tib_scalar("x", dtt)),
    "tibblify",
    "parse",
    "required"
  )
  stbl::expect_pkg_error_classes(
    tib(list(a = 1), tib_lgl_vec("x")),
    "tibblify",
    "parse",
    "required"
  )
  stbl::expect_pkg_error_classes(
    tib(list(a = 1), tib_vector("x", dtt)),
    "tibblify",
    "parse",
    "required"
  )
})

test_that("tibblify errors if type is bad", {
  stbl::expect_pkg_error_classes(
    tib(list(x = "a"), tib_lgl_vec("x")),
    "tibblify",
    "parse",
    "problem"
  )
  stbl::expect_pkg_error_classes(
    tib(list(x = "a"), tib_lgl("x")),
    "tibblify",
    "parse",
    "problem"
  )
})

test_that("tibblify errors if size is bad", {
  dtt <- vctrs::new_datetime(1)
  stbl::expect_pkg_error_classes(
    tib(list(x = c(TRUE, TRUE)), tib_lgl("x")),
    "tibblify",
    "parse",
    "not_scalar"
  )
  stbl::expect_pkg_error_classes(
    tib(list(x = c(dtt, dtt)), tib_scalar("x", dtt)),
    "tibblify",
    "parse",
    "not_scalar"
  )
})

test_that("tibblify errors if colmajor field is NULL (#noissue)", {
  spec <- tspec_df(.input_form = "colmajor", tib_int("x"), tib_int("y"))
  stbl::expect_pkg_error_classes(
    tibblify(list(x = NULL, y = 1:2), spec),
    "tibblify",
    "parse",
    "colmajor_null"
  )
})

test_that("tibblify errors if colmajor fields have different sizes (#noissue)", {
  spec <- tspec_df(.input_form = "colmajor", tib_int("x"), tib_int("y"))
  stbl::expect_pkg_error_classes(
    tibblify(list(x = 1:2, y = 1:3), spec),
    "tibblify",
    "parse",
    "colmajor_wrong_size"
  )
})

test_that("tibblify errors if required colmajor nested field is absent (#182)", {
  spec <- tspec_df(.input_form = "colmajor", tib_row("row", tib_int("a")))
  stbl::expect_pkg_error_classes(
    tibblify(list(row = list(b = 1:2)), spec),
    "tibblify",
    "parse",
    "required"
  )
})

test_that("tibblify errors if colmajor list-typed field is not a list (#noissue)", {
  stbl::expect_pkg_error_classes(
    tibblify(
      list(x = 1L),
      tspec_df(.input_form = "colmajor", tib_int_vec("x"))
    ),
    "tibblify",
    "parse",
    "non_list_element"
  )
})

test_that("tibblify errors if colmajor input is not a list (#noissue)", {
  spec <- tspec_df(.input_form = "colmajor", tib_int("x"))
  stbl::expect_pkg_error_classes(
    tibblify(1L, spec),
    "tibblify",
    "parse",
    "non_list_element"
  )
})

test_that("tibblify errors if colmajor input is unnamed (#noissue)", {
  spec <- tspec_df(.input_form = "colmajor", tib_int("x"))
  stbl::expect_pkg_error_classes(
    tibblify(list(1:2), spec),
    "tibblify",
    "parse",
    "names_is_null"
  )
})

test_that("nested data frames respect `.required = FALSE` in rowmajor specs (#182)", {
  spec <- tspec_df(
    tib_int("a"),
    tib_df(
      "b",
      tib_int("c", .required = FALSE),
      tib_int("d", .required = FALSE)
    )
  )
  ptype_b <- tibble(c = integer(), d = integer())

  # Empty data frame in a row
  x_empty <- tibble(
    a = 1:2,
    b = list(
      data.frame(c = c(1L, NA), d = c(2L, NA)),
      data.frame()
    )
  )
  expect_identical(
    tibblify(x_empty, spec),
    tibble(
      a = 1:2,
      b = vctrs::list_of(
        tibble(c = c(1L, NA), d = c(2L, NA)),
        ptype_b,
        .ptype = ptype_b
      )
    )
  )

  # Column absent from one data frame
  x_absent <- tibble(
    a = 1:2,
    b = list(
      data.frame(c = c(1L, NA), d = c(2L, NA)),
      data.frame(c = 1L)
    )
  )
  expect_identical(
    tibblify(x_absent, spec),
    tibble(
      a = 1:2,
      b = vctrs::list_of(
        tibble(c = c(1L, NA), d = c(2L, NA)),
        tibble(c = 1L, d = NA_integer_),
        .ptype = ptype_b
      )
    )
  )

  # NULL
  x_null <- tibble(
    a = 1:2,
    b = list(data.frame(c = c(1L, NA), d = c(2L, NA)), NULL)
  )
  expect_identical(
    tibblify(x_null, spec),
    tibble(
      a = 1:2,
      b = vctrs::list_of(
        tibble(c = c(1L, NA), d = c(2L, NA)),
        NULL,
        .ptype = ptype_b
      )
    )
  )
})

test_that("nested data frames from jsonlite tibblify with a guessed spec (#182)", {
  skip_if_not_installed("jsonlite")
  jsons <- c(
    '[{ "a": 1, "b": [{ "c": 1, "d": 2 }, {}] }, { "a": 2, "b": [] }]',
    '[{ "a": 1, "b": [{ "c": 1, "d": 2 }, {}] }, { "a": 2, "b": [{ "c": 1 }] }]',
    '[{ "a": 1, "b": [{ "c": 1, "d": 2 }, {}] }, { "a": 2, "b": null }]'
  )
  for (json in jsons) {
    nested_list <- jsonlite::fromJSON(json)
    spec <- guess_tspec(nested_list)
    expect_no_error(res <- tibblify(nested_list, spec))
    expect_identical(res$a, 1:2)
    expect_identical(nrow(res$b[[1]]), 2L)
  }
})

test_that("absent optional columns in data frames use `.fill` (#182)", {
  spec <- tspec_df(
    tib_int("a"),
    tib_int("b", .required = FALSE, .fill = 0L),
    tib_int_vec("c", .required = FALSE),
    tib_row("d", tib_int("e", .required = FALSE, .fill = 9L), .required = FALSE)
  )
  expect_identical(
    tibblify(tibble(a = 1:2), spec),
    tibblify(list(list(a = 1L), list(a = 2L)), spec)
  )
  expect_identical(
    tibblify(tibble(a = 1:2, b = 5:6), spec)$b,
    5:6
  )
  expect_identical(tibblify(tibble(a = 1:2), spec)$b, c(0L, 0L))
})

test_that("colmajor specs respect `.required` and `.fill` (#182, #185, #383)", {
  fields <- list(
    tib_int("a"),
    tib_int("b", .required = FALSE, .fill = 0L),
    tib_chr("c", .required = FALSE),
    tib_date("d", .required = FALSE, .fill = as.Date("2020-01-01")),
    tib_int_vec("e", .required = FALSE),
    tib_row(
      "f",
      tib_int("g", .required = FALSE, .fill = 9L),
      .required = FALSE
    ),
    tib_df("h", tib_int("i"), .required = FALSE)
  )
  spec <- tspec_df(!!!fields, .input_form = "colmajor")
  expect_identical(
    tibblify(list(a = 1:2), spec),
    tibblify(list(list(a = 1L), list(a = 2L)), tspec_df(!!!fields))
  )
  expect_identical(
    tibblify(list(a = 1:2, b = 5:6, d = as.Date(c("2021-01-01", NA))), spec)[c(
      "b",
      "d"
    )],
    tibble(b = 5:6, d = as.Date(c("2021-01-01", NA)))
  )
  expect_identical(tibblify(list(a = 1:2), spec)$f$g, c(9L, 9L))
})

test_that("colmajor specs with nothing to parse give zero rows (#182, #383)", {
  spec <- tspec_df(.input_form = "colmajor", tib_int("a", .required = FALSE))
  expect_identical(
    tibblify(list(other = 1:3), spec),
    tibble(a = integer())
  )
  stbl::expect_pkg_error_classes(
    tibblify(
      list(other = 1:3),
      tspec_df(.input_form = "colmajor", tib_int("a"))
    ),
    "tibblify",
    "parse",
    "required"
  )
})

test_that("data frames are tibblified identically for either input form (#182, #185, #383)", {
  fields <- list(
    tib_int("a"),
    tib_int("b", .required = FALSE, .fill = 0L),
    tib_date("d", .required = FALSE, .fill = as.Date("2020-01-01")),
    tib_row("r", tib_int("x", .required = FALSE))
  )
  x <- tibble(
    a = 1:2,
    d = as.Date(c("2021-01-01", "2021-01-02")),
    r = tibble(y = 1:2)
  )
  expect_identical(
    tibblify(x, tspec_df(!!!fields, .input_form = "rowmajor")),
    tibblify(x, tspec_df(!!!fields, .input_form = "colmajor"))
  )
  expect_identical(tibblify(x, tspec_df(!!!fields))$b, c(0L, 0L))
  expect_identical(
    tibblify(x, tspec_df(!!!fields))$d,
    as.Date(c("2021-01-01", "2021-01-02"))
  )

  empty <- tibble(a = integer())
  expect_identical(
    tibblify(empty, tspec_df(!!!fields, .input_form = "colmajor")),
    tibblify(empty, tspec_df(!!!fields))
  )
})

test_that("can tibblify empty objects (#204)", {
  spec <- tspec_df(tib_chr("id"))
  expect_equal(
    tibblify(list(), spec),
    tibble(id = character())
  )
  expect_equal(
    tibblify(data.frame(), spec),
    tibble(id = character())
  )
  expect_equal(
    tibblify(tibble(), spec),
    tibble(id = character())
  )
})

test_that("can tibblify discog", {
  skip_if_not_installed("repurrrsive")
  row1 <- tibble(
    instance_id = 354823933L,
    date_added = "2019-02-16T17:48:59-08:00",
    basic_information = tibble(
      labels = vctrs::list_of(
        tibble(
          name = "Tobi Records (2)",
          entity_type = "1",
          catno = "TOB-013",
          resource_url = "https://api.discogs.com/labels/633407",
          id = 633407L,
          entity_type_name = "Label"
        )
      ),
      year = 2015L,
      master_url = NA_character_,
      artists = vctrs::list_of(
        tibble(
          join = "",
          name = "Mollot",
          anv = "",
          tracks = "",
          role = "",
          resource_url = "https://api.discogs.com/artists/4619796",
          id = 4619796L
        )
      ),
      id = 7496378L,
      thumb = "https://img.discogs.com/vEVegHrMNTsP6xG_K6OuFXz4h_U=/fit-in/150x150/filters:strip_icc():format(jpeg):mode_rgb():quality(40)/discogs-images/R-7496378-1442692247-1195.jpeg.jpg",
      title = "Demo",
      formats = vctrs::list_of(
        tibble(
          descriptions = vctrs::list_of("Numbered"),
          text = "Black",
          name = "Cassette",
          qty = "1"
        )
      ),
      cover_image = "https://img.discogs.com/EmbMh7vsElksjRgoXLFSuY1sjRQ=/fit-in/500x499/filters:strip_icc():format(jpeg):mode_rgb():quality(90)/discogs-images/R-7496378-1442692247-1195.jpeg.jpg",
      resource_url = "https://api.discogs.com/releases/7496378",
      master_id = 0L
    ),
    id = 7496378L,
    rating = 0L
  )

  spec_collection <- tspec_df(
    tib_int("instance_id"),
    tib_chr("date_added"),
    tib_row(
      "basic_information",
      tib_df(
        "labels",
        tib_chr("name"),
        tib_chr("entity_type"),
        tib_chr("catno"),
        tib_chr("resource_url"),
        tib_int("id"),
        tib_chr("entity_type_name"),
      ),
      tib_int("year"),
      tib_chr("master_url"),
      tib_df(
        "artists",
        tib_chr("join"),
        tib_chr("name"),
        tib_chr("anv"),
        tib_chr("tracks"),
        tib_chr("role"),
        tib_chr("resource_url"),
        tib_int("id"),
      ),
      tib_int("id"),
      tib_chr("thumb"),
      tib_chr("title"),
      tib_df(
        "formats",
        tib_chr_vec(
          "descriptions",
          .required = FALSE,
          .input_form = "scalar_list",
        ),
        tib_chr("text", .required = FALSE),
        tib_chr("name"),
        tib_chr("qty"),
      ),
      tib_chr("cover_image"),
      tib_chr("resource_url"),
      tib_int("master_id"),
    ),
    tib_int("id"),
    tib_int("rating"),
  )

  expect_equal(tibblify(repurrrsive::discog[1], spec_collection), row1)
  spec_collection2 <- spec_collection
  spec_collection2$fields$basic_information$fields$formats$fields$descriptions <-
    tib_chr_vec("descriptions", .required = FALSE)
  expect_equal(tibblify(row1, spec_collection2), row1)

  specs_object <- tspec_row(!!!spec_collection$fields)
  expect_equal(tibblify(repurrrsive::discog[[1]], specs_object), row1)
  expect_equal(tibblify(row1, specs_object), row1)
})

test_that("get_spec works", {
  df <- tibblify(list(list(x = 1, y = "a"), list(x = 2)))
  expect_equal(get_spec(df), attr(df, "tib_spec"))
})

test_that("Can tibblify with tspec_object", {
  x <- list(id = 1, name = "Tyrion Lannister")
  spec <- tspec_object(
    id = tib_int("id"),
    name = tib_chr("name")
  )
  test_result <- tibblify(x, spec)
  expect_s3_class(test_result, "tibblify_object")
  expect_identical(attr(test_result, "tib_spec"), spec)
  expect_identical(
    unclass(test_result),
    list(id = 1L, name = "Tyrion Lannister")
  )
})

# tib_*() specific tests

test_that("tib_scalar tibblifies (#231)", {
  dtt <- vctrs::new_datetime(1, tzone = "UTC")

  # can parse
  expect_equal(tib(list(x = TRUE), tib_lgl("x")), tibble(x = TRUE))
  expect_equal(tib(list(x = dtt), tib_scalar("x", dtt)), tibble(x = dtt))

  # fallback default works
  expect_equal(tib(list(), tib_lgl("x", .required = FALSE)), tibble(x = NA))
  expect_equal(
    tib(list(), tib_int("x", .required = FALSE)),
    tibble(x = NA_integer_)
  )
  expect_equal(
    tib(list(), tib_dbl("x", .required = FALSE)),
    tibble(x = NA_real_)
  )
  expect_equal(
    tib(list(), tib_chr("x", .required = FALSE)),
    tibble(x = NA_character_)
  )
  expect_equal(
    tib(list(), tib_scalar("x", dtt, .required = FALSE)),
    tibble(x = vctrs::new_datetime(NA_real_, tzone = "UTC"))
  )

  # use fill for NULL (#231)
  expect_equal(
    tib(list(x = NULL), tib_lgl("x", .required = FALSE, .fill = FALSE)),
    tibble(x = FALSE)
  )
  expect_equal(
    tib(
      list(x = NULL),
      tib_scalar("x", vctrs::vec_ptype(dtt), .required = FALSE, .fill = dtt)
    ),
    tibble(x = dtt)
  )

  # specified default works
  expect_equal(
    tib(list(), tib_lgl("x", .required = FALSE, .fill = FALSE)),
    tibble(x = FALSE)
  )
  expect_equal(
    tib(
      list(),
      tib_scalar("x", vctrs::vec_ptype(dtt), .required = FALSE, .fill = dtt)
    ),
    tibble(x = dtt)
  )

  # transform works
  expect_equal(
    tib(list(x = TRUE), tib_lgl("x", .transform = ~ !.x)),
    tibble(x = FALSE)
  )
  expect_equal(
    tib(list(x = dtt), tib_scalar("x", dtt, .transform = ~ .x + 1)),
    tibble(x = vctrs::new_datetime(2, tzone = "UTC"))
  )
})

test_that("tib_scalar with record objects tibblify", {
  skip_on_cran()
  # skip due to issue:
  # `attr(actual$x, 'balanced')`:   <NA>
  # `attr(expected$x, 'balanced')`: TRUE
  x_rcrd <- as.POSIXlt(Sys.time(), tz = "UTC")

  expect_equal(
    tibblify(
      list(
        list(x = x_rcrd),
        list(x = x_rcrd + 1)
      ),
      tspec_df(
        x = tib_scalar("x", .ptype = x_rcrd)
      )
    ),
    tibble(x = c(x_rcrd, x_rcrd + 1))
  )

  now <- Sys.time()
  td1 <- now - (now - 100)
  td2 <- now - (now - 200)

  expect_equal(
    tibblify(
      list(
        list(timediff = td1),
        list(timediff = td2)
      ),
      tspec_df(
        timediff = tib_scalar("timediff", .ptype = td1)
      )
    ),
    tibble(timediff = c(td1, td2))
  )
})

test_that("tibblify: tib_scalar respect ptype_inner", {
  withr::local_timezone("UTC")
  f <- function(x) {
    stopifnot(is.character(x))
    as.Date(x)
  }
  spec <- tspec_df(
    tib_scalar(
      "x",
      Sys.Date(),
      .required = FALSE,
      .ptype_inner = character(),
      .fill = "2000-01-01",
      .transform = f,
    ),
  )

  expect_equal(
    tibblify(
      list(list(x = "2022-06-01"), list(x = "2022-06-02"), list()),
      spec
    ),
    tibble(x = as.Date(c("2022-06-01", "2022-06-02", "2000-01-01")))
  )

  spec2 <- tspec_df(
    tib_scalar(
      "x",
      Sys.Date(),
      .required = FALSE,
      .ptype_inner = Sys.time(),
      .fill = as.POSIXct("2000-01-01", tz = "UTC"),
      .transform = as.Date
    ),
  )
  x <- as.POSIXct("2022-06-02") + c(-60, 60)

  expect_equal(
    tibblify(
      list(list(x = x[[1]]), list(x = x[[2]]), list()),
      spec2
    ),
    tibble(x = as.Date(c("2022-06-01", "2022-06-02", "2000-01-01")))
  )
})

test_that("tib_vector tibblifies (#231)", {
  dtt <- vctrs::new_datetime(1, tzone = "UTC")

  # can parse
  expect_equal(
    tib(list(x = c(TRUE, FALSE)), tib_lgl_vec("x")),
    tibble(x = vctrs::list_of(c(TRUE, FALSE)))
  )
  expect_equal(
    tib(list(x = c(dtt, dtt + 1)), tib_vector("x", dtt)),
    tibble(x = vctrs::list_of(c(dtt, dtt + 1)))
  )

  # fallback default works
  expect_equal(
    tib(list(), tib_lgl_vec("x", .required = FALSE)),
    tibble(x = vctrs::list_of(NULL, .ptype = logical()))
  )
  expect_equal(
    tib(list(), tib_vector("x", dtt, .required = FALSE)),
    tibble(
      x = vctrs::list_of(NULL, .ptype = vctrs::new_datetime(tzone = "UTC"))
    )
  )

  # specified default works
  expect_equal(
    tib(list(), tib_lgl_vec("x", .required = FALSE, .fill = c(TRUE, FALSE))),
    tibble(x = vctrs::list_of(c(TRUE, FALSE)))
  )
  expect_equal(
    tib(
      list(),
      tib_vector("x", dtt, .required = FALSE, .fill = c(dtt, dtt + 1))
    ),
    tibble(x = vctrs::list_of(c(dtt, dtt + 1)))
  )

  # uses fill for NULL (#231)
  expect_equal(
    tib(list(x = NULL), tib_int_vec("x", .fill = 1:2)),
    tibble(x = vctrs::list_of(1:2, .ptype = integer()))
  )

  # elt_transform works
  expect_equal(
    tib(list(x = c(TRUE, FALSE)), tib_lgl_vec("x", .elt_transform = ~ !.x)),
    tibble(x = vctrs::list_of(c(FALSE, TRUE)))
  )
  expect_equal(
    tib(
      list(x = c(dtt - 1, dtt)),
      tib_vector("x", dtt, .elt_transform = ~ .x + 1)
    ),
    tibble(x = vctrs::list_of(c(dtt, dtt + 1)))
  )

  # transform works
  expect_equal(
    tib(
      list(x = c(TRUE, FALSE)),
      tib_lgl_vec(
        "x",
        .transform = ~ vctrs::new_list_of(
          purrr::map(.x, `!`),
          ptype = logical()
        )
      )
    ),
    tibble(x = vctrs::list_of(c(FALSE, TRUE)))
  )

  # keeps names
  expect_equal(
    tib(list(x = c(a = 1L, b = 2L)), tib_int_vec("x")),
    tibble(x = vctrs::list_of(c(a = 1L, b = 2L), .ptype = integer()))
  )
})

test_that("tibblify: tib_vector respect ptype_inner", {
  spec <- tspec_df(
    tib_vector(
      "x",
      Sys.Date(),
      .required = FALSE,
      .ptype_inner = character(),
      .fill = as.Date("2000-01-01"),
      .elt_transform = as.Date
    ),
  )

  expect_equal(
    tibblify(
      list(
        list(x = "2022-06-01"),
        list(x = c("2022-06-02", "2022-06-03")),
        list()
      ),
      spec
    ),
    tibble(
      x = vctrs::list_of(
        as.Date("2022-06-01"),
        as.Date(c("2022-06-02", "2022-06-03")),
        as.Date("2000-01-01")
      )
    )
  )
})

test_that("explicit NULL tibblifies", {
  x <- list(
    list(x = NULL),
    list(x = 3L),
    list()
  )

  expect_equal(
    tibblify(x, tspec_df(tib_int("x", .required = FALSE))),
    tibble(x = c(NA, 3L, NA))
  )
})

test_that("length-0 scalars are treated as empty for optional fields (#332)", {
  spec <- tspec_df(
    tib_dbl("a", .required = FALSE),
    tib_chr("b", .required = FALSE)
  )

  x <- list(
    list(a = 3, b = list()),
    list(a = 4, b = character()),
    list(a = numeric(), b = NULL)
  )

  expect_equal(
    tibblify(x, spec),
    tibble(a = c(3, 4, NA), b = c(NA_character_, NA_character_, NA_character_))
  )
})

test_that("length-0 list vectors are treated as empty for optional fields (#334)", {
  spec <- tspec_df(
    tib_dbl_vec("a", .required = FALSE),
    tib_chr_vec("b", .required = FALSE)
  )

  x <- list(
    list(a = 3),
    list(a = 3, b = NULL),
    list(a = 3, b = list()),
    list(a = list(), b = list())
  )

  expect_equal(
    tibblify(x, spec),
    tibble(
      a = vctrs::list_of(3, 3, 3, NULL, .ptype = double()),
      b = vctrs::list_of(NULL, NULL, NULL, NULL, .ptype = character())
    )
  )
})

test_that("length-0 scalars use .fill (#231)", {
  spec <- tspec_df(
    tib_dbl("a", .required = FALSE, .fill = 0),
    tib_chr("b", .required = FALSE, .fill = "unknown"),
    tib_int("c", .required = FALSE, .fill = 1L),
    tib_lgl("d", .required = FALSE, .fill = FALSE)
  )

  x <- list(
    list(a = list(), b = list(), c = list(), d = list()),
    list(a = numeric(), b = character(), c = integer(), d = logical())
  )

  expect_equal(
    tibblify(x, spec),
    tibble(
      a = c(0, 0),
      b = c("unknown", "unknown"),
      c = c(1L, 1L),
      d = c(FALSE, FALSE)
    )
  )
})

test_that("length-0 list vectors use .fill (#231)", {
  spec <- tspec_df(
    tib_dbl_vec("a", .required = FALSE, .fill = c(1, 2)),
    tib_chr_vec("b", .required = FALSE)
  )

  x <- list(
    list(a = list(), b = list())
  )

  expect_equal(
    tibblify(x, spec),
    tibble(
      a = vctrs::list_of(c(1, 2), .ptype = double()),
      b = vctrs::list_of(NULL, .ptype = character())
    )
  )
})

test_that("tib_vector accepts empty lists (#111, #231, #363)", {
  x <- list(
    list(x = 1),
    list(x = list()),
    list(x = 1:3)
  )

  expect_equal(
    tibblify(x, tspec_df(tib_int_vec("x"))),
    tibble(x = vctrs::list_of(1, integer(), 1:3))
  )

  # Empty lists go through the normal cast path.
  expect_equal(
    tibblify(
      list(list(x = list())),
      tspec_df(tib_vector("x", vctrs::new_datetime(tzone = "UTC")))
    ),
    tibble(
      x = vctrs::list_of(
        vctrs::new_datetime(tzone = "UTC"),
        .ptype = vctrs::new_datetime(tzone = "UTC")
      )
    )
  )

  # Optional fields use `.fill` for empty lists.
  expect_equal(
    tibblify(
      list(list(x = 1), list(x = list())),
      tspec_df(tib_int_vec("x", .required = FALSE, .fill = 9L))
    ),
    tibble(x = vctrs::list_of(1L, 9L))
  )
})

test_that("`vector_allows_empty_list` is deprecated (#363)", {
  skip_on_covr()
  lifecycle::expect_deprecated(
    tspec_df(.vector_allows_empty_list = TRUE),
    "0.5.0"
  )
  lifecycle::expect_deprecated(tspec_object(vector_allows_empty_list = TRUE))
  lifecycle::expect_deprecated(tspec_row(.vector_allows_empty_list = FALSE))
  lifecycle::expect_deprecated(
    tspec_recursive(.children = "x", .vector_allows_empty_list = TRUE)
  )
})

test_that("tibblify: tib_vector creates tibble with values_to", {
  spec <- tib_int_vec("x", .values_to = "val")
  expect_equal(
    tib(list(x = 1:2), spec),
    tibble(x = vctrs::list_of(tibble(val = 1:2)))
  )

  # can handle NULL
  expect_equal(
    tib(list(x = NULL), spec),
    tibble(x = vctrs::list_of(NULL, .ptype = tibble(val = 1:2)))
  )

  # can handle empty vector
  expect_equal(
    tib(list(x = integer()), spec),
    tibble(x = vctrs::list_of(tibble(val = integer())))
  )

  spec2 <- tib_int_vec(
    "x",
    .required = FALSE,
    .fill = c(1:2),
    .values_to = "val"
  )
  # can use default
  expect_equal(
    tib(list(), spec2),
    tibble(x = vctrs::list_of(tibble(val = 1:2)))
  )
})

test_that("tibblify: tib_vector can parse scalar list", {
  spec <- tib_int_vec("x", .input_form = "scalar_list")
  expect_equal(
    tib(list(x = list(1, NULL, 3)), spec),
    tibble(x = vctrs::list_of(c(1L, NA, 3L)))
  )

  # handles `NULL`
  expect_equal(
    tibblify(
      list(list(x = list(1, 2)), list(x = NULL)),
      tspec_df(x = spec)
    ),
    tibble(x = vctrs::list_of(1:2, NULL))
  )

  # handles empty list
  expect_equal(
    tibblify(
      list(list(x = list(1, 2)), list(x = list())),
      tspec_df(x = spec)
    ),
    tibble(x = vctrs::list_of(1:2, integer()))
  )

  # checks that input is a list
  stbl::expect_pkg_error_classes(
    tib(list(x = 1), spec),
    "tibblify",
    "parse",
    "vector_non_list_element"
  )

  # each element must have size 1
  stbl::expect_pkg_error_classes(
    tib(list(x = list(1, 1:2)), spec),
    "tibblify",
    "parse",
    "vector_wrong_size_element"
  )
  stbl::expect_pkg_error_classes(
    tib(list(x = list(integer())), spec),
    "tibblify",
    "parse",
    "vector_wrong_size_element"
  )

  # each element must have size 1 also after encountering a NULL
  stbl::expect_pkg_error_classes(
    tib(list(x = list(NULL, 1, 1:2)), spec),
    "tibblify",
    "parse",
    "vector_wrong_size_element"
  )

  # each element must have the correct type
  stbl::expect_pkg_error_classes(
    tib(list(x = list(1, "a")), spec),
    "tibblify",
    "parse",
    "problem"
  )
})

test_that("tibblify: tib_vector can parse object", {
  spec <- tib_int_vec("x", .input_form = "object")
  expect_equal(
    tib(list(x = list(a = 1, b = NULL, c = 3)), spec),
    tibble(x = vctrs::list_of(c(1L, NA, 3L)))
  )

  stbl::expect_pkg_error_classes(
    tib(list(x = list(1, 2)), spec),
    "tibblify",
    "parse",
    "object_vector_names_is_null"
  )

  # partial or duplicate names are not checked (#103)
  expect_equal(
    tib(list(x = list(a = 1, 2)), spec),
    tibble(x = vctrs::list_of(c(1L, 2L)))
  )

  expect_equal(
    tib(list(x = list(a = 1, a = 2)), spec),
    tibble(x = vctrs::list_of(c(1L, 2L)))
  )

  # must be a list
  stbl::expect_pkg_error_classes(
    tib(list(x = 1), spec),
    "tibblify",
    "parse",
    "vector_non_list_element"
  )

  # each element must have size 1
  stbl::expect_pkg_error_classes(
    tib(list(x = list(a = 1, b = 1:2)), spec),
    "tibblify",
    "parse",
    "vector_wrong_size_element"
  )
})

test_that("tibblify: tib_vector creates tibble with names_to", {
  # TODO not quite sure whether `val` should be named
  expect_equal(
    tib(
      list(x = c(a = 1L, b = 2L)),
      tib_int_vec("x", .names_to = "name", .values_to = "val")
    ),
    tibble(
      x = vctrs::list_of(
        tibble(name = c("a", "b"), val = c(a = 1L, b = 2L)),
        .ptype = tibble(name = character(), val = integer())
      )
    )
  )

  # can handle missing names
  expect_equal(
    tib(
      list(x = 1:2),
      tib_int_vec("x", .names_to = "name", .values_to = "val")
    ),
    tibble(x = vctrs::list_of(tibble(name = NA_character_, val = 1:2)))
  )

  spec <- tib_int_vec(
    "x",
    .input_form = "object",
    .values_to = "val",
    .names_to = "name"
  )
  expect_equal(
    tib(list(x = list(a = 1, b = NULL)), spec),
    tibble(x = vctrs::list_of(tibble(name = c("a", "b"), val = c(1L, NA))))
  )

  # # names of default value are used
  spec2 <- tib_int_vec(
    "x",
    .fill = c(x = 1L, y = 2L),
    .required = FALSE,
    .input_form = "object",
    .values_to = "val",
    .names_to = "name"
  )
  expect_equal(
    tib(list(a = 1), spec2),
    tibble(x = vctrs::list_of(tibble(name = c("x", "y"), val = c(1L, 2L))))
  )

  spec3 <- tib_int_vec("x", .values_to = "val", .names_to = "name")
  expect_equal(
    tib(list(x = c(a = 1, b = NA)), spec3)$x[[1]],
    tibble(name = c("a", "b"), val = c(a = 1L, b = NA))
  )
})

test_that("tib_variant tibblifies (#231)", {
  # can parse
  expect_equal(
    tibblify(
      list(list(x = TRUE), list(x = 1)),
      tspec_df(x = tib_variant("x"))
    ),
    tibble(x = list(TRUE, 1))
  )

  expect_equal(
    tibblify(
      list(x = TRUE),
      tspec_row(x = tib_variant("x"))
    ),
    tibble(x = list(TRUE))
  )

  # errors if required but absent
  stbl::expect_pkg_error_classes(
    tibblify(
      list(list(x = TRUE), list(zzz = 1)),
      tspec_df(x = tib_variant("x"))
    ),
    "tibblify",
    "parse",
    "required"
  )

  # fallback default works
  expect_equal(
    tibblify(
      list(list(), list(x = 1)),
      tspec_df(x = tib_variant("x", .required = FALSE))
    ),
    tibble(x = list(NULL, 1))
  )

  # specified default works
  expect_equal(
    tibblify(
      list(list()),
      tspec_df(x = tib_variant("x", .required = FALSE, .fill = 1))
    ),
    tibble(x = list(1))
  )

  # uses fill for NULL (#231)
  expect_equal(
    tibblify(
      list(list(x = NULL)),
      tspec_df(x = tib_variant("x", .fill = 1))
    ),
    tibble(x = list(1))
  )

  # transform works
  expect_equal(
    tibblify(
      list(list(x = c(TRUE, FALSE)), list(x = 1)),
      tspec_df(x = tib_variant("x", .required = FALSE, .transform = lengths))
    ),
    tibble(x = c(2L, 1L))
  )

  # elt_transform works
  expect_equal(
    tibblify(
      list(list(x = c(TRUE, FALSE)), list(x = 1)),
      tspec_df(
        x = tib_variant("x", .required = FALSE, .elt_transform = ~ length(.x))
      )
    ),
    tibble(x = list(2, 1))
  )
})

test_that("tib_row tibblifies", {
  # can parse
  expect_equal(
    tibblify(
      list(
        list(x = list(a = TRUE)),
        list(x = list(a = FALSE))
      ),
      tspec_df(x = tib_row("x", a = tib_lgl("a")))
    ),
    tibble(x = tibble(a = c(TRUE, FALSE)))
  )

  # errors if required but absent
  stbl::expect_pkg_error_classes(
    tibblify(
      list(
        list(x = list(a = TRUE)),
        list()
      ),
      tspec_df(x = tib_row("x", a = tib_lgl("a")))
    ),
    "tibblify",
    "parse",
    "required"
  )

  # fallback default works
  expect_equal(
    tibblify(
      list(
        list(x = list(a = 1)),
        list(x = list()),
        list()
      ),
      tspec_df(
        x = tib_row(
          "x",
          .required = FALSE,
          a = tib_int("a", .required = FALSE, .fill = -1)
        )
      )
    ),
    tibble(x = tibble(a = c(1L, -1L, -1L)))
  )

  # can handle NULL
  # TODO not quite sure about this
  expect_equal(
    tibblify(
      list(
        list(x = NULL)
      ),
      tspec_df(
        x = tib_row(
          "x",
          .required = FALSE,
          a = tib_int("a", .required = FALSE, .fill = -1)
        )
      )
    ),
    tibble(x = tibble(a = -1L))
  )
})

test_that("tib_df tibblifies", {
  # can parse
  expect_equal(
    tibblify(
      list(
        list(
          x = list(
            list(a = TRUE),
            list(a = FALSE)
          )
        )
      ),
      tspec_df(x = tib_df("x", a = tib_lgl("a")))
    ),
    tibble(x = vctrs::list_of(tibble(a = c(TRUE, FALSE))))
  )

  # errors if required but absent
  stbl::expect_pkg_error_classes(
    tibblify(
      list(
        list(
          x = list(
            list(a = TRUE),
            list(a = FALSE)
          )
        ),
        list(a = 1)
      ),
      tspec_df(x = tib_df("x", a = tib_lgl("a")))
    ),
    "tibblify",
    "parse",
    "required"
  )

  # correct path `[[1]]$x[[2]]$a`
  stbl::expect_pkg_error_classes(
    tibblify(
      list(
        list(
          x = list(
            list(a = TRUE),
            list()
          )
        )
      ),
      tspec_df(x = tib_df("x", a = tib_lgl("a")))
    ),
    "tibblify",
    "parse",
    "required"
  )

  # fallback default works
  expect_equal(
    tibblify(
      list(
        list(
          x = list(
            list(a = TRUE),
            list(a = FALSE)
          )
        ),
        list(x = list()),
        list()
      ),
      tspec_df(
        x = tib_df("x", .required = FALSE, a = tib_lgl("a", .required = FALSE))
      )
    ),
    tibble(
      x = vctrs::list_of(
        tibble(a = c(TRUE, FALSE)),
        tibble(a = logical()),
        NULL
      )
    )
  )

  # can handle NULL
  expect_equal(
    tibblify(
      list(list(x = NULL)),
      tspec_df(tib_df("x", tib_lgl("a")))
    ),
    tibble(x = vctrs::list_of(NULL, .ptype = tibble(a = logical())))
  )

  # can handle every `tib_*()`
  dtt <- vctrs::new_datetime(1, tzone = "UTC")
  x <- list(
    atomic_scalar = 1L,
    scalar = dtt,
    vector = 1:2,
    variant = list(1L, "a"),
    row = list(a = 1, b = "b"),
    df = list(list(x = 1))
  )
  spec <- tspec_df(
    tib_df(
      "df",
      tib_int("atomic_scalar"),
      tib_scalar("scalar", dtt),
      tib_int_vec("vector"),
      tib_variant("variant"),
      tib_row("row", tib_int("a"), tib_chr("b")),
      tib_df("df", tib_int("x")),
    )
  )

  # This also tests whether the ptypes are calculated correctly
  expect_equal(
    tibblify(list(list(df = list(x))), spec),
    structure(
      tibble(
        df = vctrs::list_of(
          tibble(
            atomic_scalar = 1L,
            scalar = dtt,
            vector = vctrs::list_of(1:2),
            variant = list(list(1L, "a")),
            row = tibble(a = 1L, b = "b"),
            df = vctrs::list_of(tibble(x = 1L))
          )
        )
      )
    )
  )
})

test_that("tibblify: tib_df can use names_to", {
  spec <- tspec_df(x = tib_df("x", a = tib_lgl("a"), .names_to = "name"))
  expect_equal(
    tibblify(
      list(
        list(
          x = list(
            a = list(a = TRUE),
            b = list(a = FALSE)
          )
        )
      ),
      spec
    ),
    tibble(x = vctrs::list_of(tibble(name = c("a", "b"), a = c(TRUE, FALSE))))
  )
})

test_that("tibblify: names_to works", {
  # can parse
  expect_equal(
    tibblify(
      list(
        a = list(x = TRUE),
        b = list(x = FALSE)
      ),
      tspec_df(x = tib_lgl("x"), .names_to = "nms")
    ),
    tibble(nms = c("a", "b"), x = c(TRUE, FALSE))
  )

  # works with partial names
  expect_equal(
    tibblify(
      list(
        a = list(x = TRUE),
        list(x = FALSE)
      ),
      tspec_df(x = tib_lgl("x"), .names_to = "nms")
    ),
    tibble(nms = c("a", ""), x = c(TRUE, FALSE))
  )

  # works for missing names
  expect_equal(
    tibblify(
      list(
        list(x = TRUE),
        list(x = FALSE)
      ),
      tspec_df(x = tib_lgl("x"), .names_to = "nms")
    ),
    tibble(nms = c("", ""), x = c(TRUE, FALSE))
  )
})

test_that("tibble input tibblifies", {
  df <- tibble(x = 1:2, y = c("a", "b"))

  expect_equal(
    tibblify(
      df,
      tspec_df(
        x = tib_int("x"),
        y = tib_chr("y")
      )
    ),
    df
  )

  df2 <- tibble(x = 1:2, y = c("a", "b"), df = tibble(z = 3:4))

  expect_equal(
    tibblify(
      df2,
      tspec_df(
        x = tib_int("x"),
        y = tib_chr("y"),
        df = tib_row(
          "df",
          z = tib_int("z"),
        )
      )
    ),
    df2
  )
})

test_that("tibble with list columns tibblify (#43)", {
  x <- tibble::tibble(x = list(1:3, NULL, 1:2))
  expect_equal(
    tibblify(x, tspec_df(x = tib_int_vec("x"))),
    tibble(x = vctrs::list_of(1:3, NULL, 1:2))
  )

  y <- tibble::tibble(x = list(tibble(a = 1:2), NULL, tibble(a = 1)))
  spec <- tspec_df(x = tib_df("x", tib_dbl("a"), .required = FALSE))
  expect_equal(
    tibblify(y, tspec_df(x = tib_df("x", tib_dbl("a")))),
    tibble(x = vctrs::list_of(tibble(a = 1:2), NULL, tibble(a = 1)))
  )
})

test_that("nested keys tibblify", {
  expect_equal(
    tibblify(
      list(list(x = list(y = list(z = 1)))),
      tspec_df(xyz = tib_int(c("x", "y", "z")))
    ),
    tibble(xyz = 1)
  )

  spec <- tspec_df(
    afk = tib_chr(c("a", "f", "k")),
    ael = tib_int(c("a", "e", "l")),
    aek = tib_dbl(c("a", "e", "k"))
  )

  out <- tibblify(
    list(
      list(
        a = list(
          e = list(k = -0.1, l = 1L),
          f = list(k = "a")
        )
      ),
      list(
        a = list(
          e = list(k = +0.2, l = 2L),
          f = list(k = "b")
        )
      )
    ),
    spec
  )
  expect_equal(
    out,
    tibble(afk = c("a", "b"), ael = 1:2, aek = c(-0.1, +0.2))
  )
})

test_that("empty spec tibblifies", {
  expect_equal(
    tibblify(
      list(list(), list()),
      tspec_df()
    ),
    tibble(.rows = 2)
  )

  expect_equal(
    tibblify(
      list(),
      tspec_df()
    ),
    tibble()
  )

  expect_equal(
    tibblify(
      list(list(x = list()), list(x = list())),
      tspec_df(x = tib_row("x"))
    ),
    tibble(x = tibble(.rows = 2), .rows = 2)
  )

  expect_equal(
    tibblify(
      list(),
      tspec_df(x = tib_row("x", .required = FALSE))
    ),
    tibble(x = tibble())
  )
})

test_that("tibblify does not confuse key order due to case (#96)", {
  skip_on_cran()
  withr::local_collate("en_US.UTF-8")
  spec <- tspec_object(
    B = tib_int("B", .required = FALSE),
    a = tib_int("a", .required = FALSE),
  )
  expect_equal(
    tibblify(list(B = 1), spec),
    structure(list(B = 1, a = NA_integer_), class = "tibblify_object")
  )
})

test_that("friendlier coercion: false lists unlist to the correct type (#330)", {
  spec <- tspec_df(
    tib_dbl_vec("a"),
    tib_chr_vec("b")
  )
  x <- tibblify(list(list(a = 1:3, b = c("a", "b", "c"))), spec)
  expect_no_error({
    y <- tibblify(list(list(a = list(1L, 2L, 3L), b = c("a", "b", "c"))), spec)
  })
  expect_no_error({
    z <- tibblify(list(list(a = 1:3, b = list("a", "b", "c"))), spec)
  })
  expect_no_error({
    w <- tibblify(list(list(a = c("1", "2", "3"), b = c("a", "b", "c"))), spec)
  })
  expect_identical(x, y)
  expect_identical(x, z)
  expect_identical(x, w)
})

test_that("friendlier coercion: scalars with false list or lossy-free coercion (#330)", {
  spec <- tspec_df(
    tib_dbl("a"),
    tib_chr("b")
  )
  x <- tibblify(list(list(a = 1L, b = "a")), spec)
  expect_no_error({
    y <- tibblify(list(list(a = list(1L), b = list("a"))), spec)
  })
  expect_no_error({
    z <- tibblify(list(list(a = 1L, b = list("a"))), spec)
  })
  expect_identical(x, y)
  expect_identical(x, z)
})

test_that("friendlier coercion: false lists unlist to lgl and int (#330)", {
  ref_lgl <- tibblify(list(list(x = TRUE)), tspec_df(tib_lgl("x")))
  expect_identical(
    tibblify(list(list(x = list(TRUE))), tspec_df(tib_lgl("x"))),
    ref_lgl
  )
  ref_lgl_vec <- tibblify(
    list(list(x = c(TRUE, FALSE))),
    tspec_df(tib_lgl_vec("x"))
  )
  expect_identical(
    tibblify(list(list(x = list(TRUE, FALSE))), tspec_df(tib_lgl_vec("x"))),
    ref_lgl_vec
  )
  ref_int <- tibblify(list(list(x = 1L)), tspec_df(tib_int("x")))
  expect_identical(
    tibblify(list(list(x = list(1L))), tspec_df(tib_int("x"))),
    ref_int
  )
  ref_int_vec <- tibblify(list(list(x = c(1L, 2L))), tspec_df(tib_int_vec("x")))
  expect_identical(
    tibblify(list(list(x = list(1L, 2L))), tspec_df(tib_int_vec("x"))),
    ref_int_vec
  )
})

test_that("tolerant_vec_cast: false list with list() ptype falls through to vctrs (#330)", {
  expect_no_error(
    tibblify(list(list(x = list(1L))), tspec_df(tib_vector("x", list())))
  )
})

test_that("friendlier coercion: lossless dbl/lgl atomic mismatches (#330)", {
  expect_identical(
    tibblify(list(list(x = 1.0)), tspec_df(tib_lgl("x"))),
    tibble(x = TRUE)
  )
  expect_identical(
    tibblify(list(list(x = TRUE)), tspec_df(tib_int("x"))),
    tibble(x = 1L)
  )
  expect_identical(
    tibblify(list(list(x = TRUE)), tspec_df(tib_dbl("x"))),
    tibble(x = 1.0)
  )
  expect_identical(
    tibblify(list(list(x = 1L)), tspec_df(tib_lgl("x"))),
    tibble(x = TRUE)
  )
})

test_that("tolerant_vec_cast: unsupported coercions produce errors (#330, #340)", {
  stbl::expect_pkg_error_classes(
    tibblify(list(list(x = 1 + 0i)), tspec_df(tib_lgl("x"))),
    "tibblify",
    "parse",
    "problem"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(list(x = 1 + 1i)), tspec_df(tib_dbl("x"))),
    "tibblify",
    "parse",
    "problem"
  )
  expect_identical(
    tibblify(list(list(x = 1 + 0i)), tspec_df(tib_dbl("x"))),
    tibble(x = 1)
  )
  expect_no_error(tibblify(list(list(x = 1L)), tspec_df(tib_chr("x"))))
})

test_that("friendlier coercion: int/lgl/dbl/fct to chr (#340)", {
  spec <- tspec_df(tib_chr("x"))
  expect_identical(tibblify(list(list(x = 1L)), spec), tibble(x = "1"))
  expect_identical(tibblify(list(list(x = TRUE)), spec), tibble(x = "TRUE"))
  expect_identical(tibblify(list(list(x = 1.5)), spec), tibble(x = "1.5"))
  expect_identical(
    tibblify(list(list(x = factor("a", levels = c("a", "b")))), spec),
    tibble(x = "a")
  )
})

test_that("friendlier coercion: false list to fct (#340)", {
  fct_ptype <- factor(levels = c("a", "b", "c"))
  spec <- tspec_df(tib_scalar("x", fct_ptype))
  ref <- tibblify(list(list(x = "a")), spec)
  expect_identical(tibblify(list(list(x = list("a"))), spec), ref)
})

test_that("friendlier coercion: invalid values to fct error (#340)", {
  fct_ptype <- factor(levels = c("a", "b", "c"))
  spec <- tspec_df(tib_scalar("x", fct_ptype))

  stbl::expect_pkg_error_classes(
    tibblify(list(list(x = "z")), spec),
    "tibblify",
    "parse",
    "problem"
  )
  stbl::expect_pkg_error_classes(
    tibblify(list(list(x = list("z"))), spec),
    "tibblify",
    "parse",
    "problem"
  )
})

test_that("friendlier coercion: flat classed lists of strings to chr (#340)", {
  spec <- tspec_df(tib_chr("x"))
  x <- structure(list("a"), class = "foo")

  expect_identical(tibblify(list(list(x = x)), spec), tibble(x = "a"))
})

test_that("errors in .transform are classed and report the path (#152)", {
  x <- list(list(x = 1), list(x = 2))

  spec <- tspec_df(tib_chr("x", .transform = stop))
  stbl::expect_pkg_error_snapshot(
    tibblify(x, spec),
    "tibblify",
    "parse",
    "transform"
  )

  spec <- tspec_df(tib_chr("x", .transform = \(x) stop("boom")))
  stbl::expect_pkg_error_snapshot(
    tibblify(x, spec),
    "tibblify",
    "parse",
    "transform"
  )
})

test_that("errors in .elt_transform are classed (#152)", {
  x <- list(list(x = "a"))

  spec <- tspec_df(tib_chr_vec("x", .elt_transform = \(x) stop("boom")))
  stbl::expect_pkg_error_snapshot(
    tibblify(x, spec),
    "tibblify",
    "parse",
    "transform"
  )

  spec <- tspec_df(tib_chr_vec("x", .elt_transform = stop))
  stbl::expect_pkg_error_snapshot(
    tibblify(x, spec),
    "tibblify",
    "parse",
    "transform"
  )
})

test_that("errors in a named .transform report its name (#152)", {
  my_transform <- function(x) stop("boom")
  x <- list(list(x = 1))

  spec <- tspec_df(tib_chr("x", .transform = my_transform))
  expect_identical(spec$fields$x$transform_name, "my_transform")
  cnd <- rlang::catch_cnd(tibblify(x, spec), "tibblify-error-parse-transform")
  expect_identical(cnd$parent$call, quote(my_transform()))

  spec <- tspec_df(tib_chr_vec("x", .elt_transform = my_transform))
  expect_identical(spec$fields$x$elt_transform_name, "my_transform")
  cnd <- rlang::catch_cnd(tibblify(x, spec), "tibblify-error-parse-transform")
  expect_identical(cnd$parent$call, quote(my_transform()))
})

test_that("errors in a package .transform report the package (#152)", {
  spec <- tspec_df(tib_chr("x", .transform = stats::setNames))
  cnd <- rlang::catch_cnd(
    tibblify(list(list(x = 1)), spec),
    "tibblify-error-parse-transform"
  )
  expect_identical(cnd$parent$call, quote(stats::setNames()))
})


test_that("specs lacking transform names fall back to a lookup (#152)", {
  # Specs saved before names were recorded lack these fields.
  my_transform <- function(x) stop("boom")
  x <- list(list(x = 1))

  spec <- tspec_df(tib_chr("x", .transform = my_transform))
  spec$fields$x$transform_name <- NULL
  cnd <- rlang::catch_cnd(tibblify(x, spec), "tibblify-error-parse-transform")
  expect_identical(cnd$parent$call, quote(my_transform()))

  spec <- tspec_df(tib_chr_vec("x", .elt_transform = my_transform))
  spec$fields$x$elt_transform_name <- NULL
  cnd <- rlang::catch_cnd(tibblify(x, spec), "tibblify-error-parse-transform")
  expect_identical(cnd$parent$call, quote(my_transform()))

  # No name is recorded or findable for these, so the argument names are used.
  fns <- list(f = function(x) stop("other"))
  spec <- tspec_df(tib_chr("x", .transform = fns$f))
  expect_false("transform_name" %in% names(spec$fields$x))
  cnd <- rlang::catch_cnd(tibblify(x, spec), "tibblify-error-parse-transform")
  expect_identical(cnd$parent$call, quote(.transform()))

  spec <- tspec_df(tib_chr_vec("x", .elt_transform = fns$f))
  expect_false("elt_transform_name" %in% names(spec$fields$x))
  cnd <- rlang::catch_cnd(tibblify(x, spec), "tibblify-error-parse-transform")
  expect_identical(cnd$parent$call, quote(.elt_transform()))
})

test_that("a recorded transform name takes precedence over a lookup (#152)", {
  my_transform <- function(x) stop("boom")
  spec <- tspec_df(tib_chr("x", .transform = my_transform))
  spec$fields$x$transform_name <- "recorded_name"
  cnd <- rlang::catch_cnd(
    tibblify(list(list(x = 1)), spec),
    "tibblify-error-parse-transform"
  )
  expect_identical(cnd$parent$call, quote(recorded_name()))
})
