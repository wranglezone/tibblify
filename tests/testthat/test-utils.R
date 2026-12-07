test_that(".check_list() accepts lists and NULL when allowed (#noissue)", {
  expect_null(.check_list(list(1, 2, 3)))
  expect_null(.check_list(NULL, allow_null = TRUE))
})

test_that(".check_list() errors for non-lists (#noissue)", {
  expect_error(.check_list(1), "must be a list")
})

test_that(".check_list() errors for missing input (#noissue)", {
  expect_error(.check_list(1), "must be a list")
  stbl::expect_pkg_error_classes(.check_list(), "tibblify", "arg", "missing")
})

test_that(".check_arg_different() validates argument values (#noissue)", {
  expect_no_error(.check_arg_different(arg = 1, a = 2, b = 3))
  stbl::expect_pkg_error_classes(
    .check_arg_different(arg = 1, a = 1),
    "tibblify",
    "arg",
    "same_value"
  )
})

test_that(".path_to_string() formats root and nested paths (#noissue)", {
  expect_identical(.path_to_string(list(-1L, list())), "x")
  expect_identical(
    .path_to_string(list(2L, list("a", "b", 0L, "c"))),
    "x$a$b[[1]]"
  )
})

test_that("error helpers report contextual path information (#182)", {
  path <- list(0L, list("a"))
  stbl::expect_pkg_error_classes(
    .stop_required(list(1L, list("a", "b"))),
    "tibblify",
    "parse",
    "required"
  )
  stbl::expect_pkg_error_classes(
    .stop_scalar(path, 2),
    "tibblify",
    "parse",
    "not_scalar"
  )
  stbl::expect_pkg_error_classes(
    .stop_duplicate_name(path, "nm"),
    "tibblify",
    "parse",
    "duplicate_name"
  )
  stbl::expect_pkg_error_classes(
    .stop_empty_name(path, 0L),
    "tibblify",
    "parse",
    "empty_name"
  )
  stbl::expect_pkg_error_classes(
    .stop_names_is_null(path),
    "tibblify",
    "parse",
    "names_is_null"
  )
  stbl::expect_pkg_error_classes(
    .stop_object_vector_names_is_null(path),
    "tibblify",
    "parse",
    "object_vector_names_is_null"
  )
  stbl::expect_pkg_error_classes(
    .stop_vector_non_list_element(path, "object", 1),
    "tibblify",
    "parse",
    "vector_non_list_element"
  )
  stbl::expect_pkg_error_classes(
    .stop_vector_wrong_size_element(path, "scalar_list", list(1, 1:2, NULL)),
    "tibblify",
    "parse",
    "vector_wrong_size_element"
  )
  stbl::expect_pkg_error_classes(
    .stop_vector_wrong_size_element(path, "object", list(1, 1:2, NULL)),
    "tibblify",
    "parse",
    "vector_wrong_size_element"
  )
  stbl::expect_pkg_error_classes(
    .stop_colmajor_null(path),
    "tibblify",
    "parse",
    "colmajor_null"
  )
  stbl::expect_pkg_error_classes(
    .stop_colmajor_wrong_size_element(path, 1, list(0L, list("b")), 2),
    "tibblify",
    "parse",
    "colmajor_wrong_size"
  )
  stbl::expect_pkg_error_classes(
    .stop_non_list_element(path, 1),
    "tibblify",
    "parse",
    "non_list_element"
  )
})

test_that(".stop_non_list() and .stop_internal_c() are classed (#388)", {
  stbl::expect_pkg_error_classes(
    .stop_non_list(),
    "tibblify",
    "shape",
    "non_list"
  )
  stbl::expect_pkg_error_classes(
    .stop_internal_c("Field `{x}` not found"),
    "tibblify",
    "internal",
    "c_code"
  )
})

test_that("C code errors for non-lists are classed (#388)", {
  stbl::expect_pkg_error_classes(
    .is_list_of_null(1),
    "tibblify",
    "shape",
    "non_list"
  )
  stbl::expect_pkg_error_classes(
    .list_is_list_of_null(list(1)),
    "tibblify",
    "shape",
    "non_list"
  )
})

test_that("internal errors from C code are classed (#388)", {
  stbl::expect_pkg_error_classes(
    .Call(ffi_tibblify, list(), list(a = 1), list(NULL, NULL)),
    "tibblify",
    "internal",
    "c_code"
  )
})

test_that(".check_tspec() accepts specs and errors for non-specs (#noissue)", {
  spec <- tspec_df(a = tib_int("a"))
  expect_identical(.check_tspec(spec), spec)
  stbl::expect_pkg_error_classes(
    .check_tspec(list()),
    "tibblify",
    "tspec",
    "non_tspec"
  )
})

test_that(".vec_flatten() simplifie lists (#noissue)", {
  expect_identical(
    .vec_flatten(list(1:2, 3:4), ptype = integer()),
    c(1L, 2L, 3L, 4L)
  )
})

test_that(".compat_map_chr() maps to character vectors (#noissue)", {
  expect_identical(.compat_map_chr(1:3, as.character), c("1", "2", "3"))
})

test_that(".with_indexed_errors() rethrows purrr indexed errors (#noissue)", {
  ok <- .with_indexed_errors(
    purrr::map(1:2, \(x) x + 1),
    "bad at {cnd$location}",
    c("parse", "problem")
  )
  expect_identical(ok, list(2, 3))

  stbl::expect_pkg_error_classes(
    .with_indexed_errors(
      purrr::map(1:2, \(x) if (x == 2) rlang::abort("boom") else x),
      "bad at {cnd$location}",
      c("parse", "problem")
    ),
    "tibblify",
    "parse",
    "problem"
  )
})

test_that(".is_url_string() detects http and https URLs (#noissue)", {
  expect_true(.is_url_string("https://example.com"))
  expect_true(.is_url_string("http://example.com"))
  expect_false(.is_url_string("ftp://example.com"))
  expect_false(.is_url_string(c("https://example.com", "https://example.org")))
})

test_that(".cast_fill() uses stbl-style coercion for plain atomic targets (#337, #340)", {
  # lossless coercions
  expect_equal(.cast_fill("TRUE", logical()), TRUE)
  expect_equal(.cast_fill("1", integer()), 1L)
  expect_equal(.cast_fill("1.5", double()), 1.5)
  expect_equal(.cast_fill(1L, double()), 1.0)
  expect_equal(.cast_fill(TRUE, integer()), 1L)

  # chr target falls back to vctrs (strict)
  expect_equal(.cast_fill("a", character()), "a")
  expect_equal(.cast_fill(1L, character()), "1")

  # classed types fall back to vctrs
  t <- as.POSIXct("2024-01-01", tz = "UTC")
  expect_equal(.cast_fill(t, t), t)
})

test_that(".cast_fill() uses stbl coercion for chr and fct targets (#340)", {
  # chr target: int/lgl/dbl/fct -> chr
  expect_equal(.cast_fill(1L, character()), "1")
  expect_equal(.cast_fill(TRUE, character()), "TRUE")
  expect_equal(.cast_fill(1.5, character()), "1.5")
  expect_equal(.cast_fill(factor("a", levels = c("a", "b")), character()), "a")

  # fct target: chr -> fct
  fct_ptype <- factor(levels = c("a", "b", "c"))
  expect_equal(
    .cast_fill("a", fct_ptype),
    factor("a", levels = c("a", "b", "c"))
  )
  expect_error(.cast_fill("d", fct_ptype))
  expect_error(.cast_fill("a", complex())) # switch fallthrough to vctrs
})
