test_that("errors on invalid `.key` (#380)", {
  stbl::expect_pkg_error_classes(
    tib_scalar(character(), logical()),
    "stbl",
    "size_too_small"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar(NA_character_, logical()),
    "stbl",
    "bad_na"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar("", logical()),
    "stbl",
    "n_characters",
    "too_few"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar(new.env(), logical()),
    "stbl",
    "coerce",
    "character"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar(c("x", NA), logical()),
    "stbl",
    "bad_na"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar(c("x", ""), logical()),
    "stbl",
    "n_characters",
    "too_few"
  )
})

test_that("errors on invalid `.required` (#380)", {
  stbl::expect_pkg_error_classes(
    tib_scalar("x", logical(), .required = logical()),
    "stbl",
    "bad_empty"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar("x", logical(), .required = NA),
    "stbl",
    "bad_na"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar("x", logical(), .required = "x"),
    "stbl",
    "incompatible_values",
    "logical"
  )
  stbl::expect_pkg_error_classes(
    tib_scalar("x", logical(), .required = c(TRUE, FALSE)),
    "stbl",
    "non_scalar"
  )
})

test_that("errors if dots are not empty", {
  expect_snapshot({
    (expect_error(tib_scalar("x", logical(), TRUE)))
  })
})

test_that("tib_scalar checks arguments", {
  skip_if_not_installed("stbl", "0.5.0")
  model <- lm(Sepal.Length ~ Sepal.Width, data = iris)
  # .ptype
  expect_snapshot({
    (expect_error(tib_scalar("x", model)))
  })

  # .ptype_inner
  expect_snapshot({
    (expect_error(tib_scalar("x", character(), .ptype_inner = model)))
  })

  # .fill
  expect_snapshot({
    (expect_error(tib_scalar("x", integer(), .fill = integer())))
    (expect_error(tib_scalar("x", integer(), .fill = 1:2)))
    (expect_error(tib_scalar("x", integer(), .fill = "a")))
  })

  # .ptype_inner + .fill: int coerces to chr
  expect_equal(
    tib_scalar("x", character(), .fill = 0L, .ptype_inner = character())$fill,
    "0"
  )

  # .transform
  expect_snapshot({
    (expect_error(tib_scalar("x", integer(), .transform = integer())))
  })
})

test_that("tib_vector checks arguments (#380)", {
  # .input_form
  expect_snapshot({
    (expect_error(tib_vector("x", integer(), .input_form = "v")))
  })

  model <- lm(Sepal.Length ~ Sepal.Width, data = iris)
  # .ptype
  expect_snapshot({
    (expect_error(tib_vector("x", .ptype = model)))
  })

  # .ptype_inner
  expect_snapshot({
    (expect_error(tib_vector("x", character(), .ptype_inner = model)))
  })

  # .values_to
  stbl::expect_pkg_error_classes(
    tib_vector("x", integer(), .values_to = NA),
    "stbl",
    "bad_na"
  )
  stbl::expect_pkg_error_classes(
    tib_vector("x", integer(), .values_to = new.env()),
    "stbl",
    "coerce",
    "character"
  )
  stbl::expect_pkg_error_classes(
    tib_vector("x", integer(), .values_to = c("a", "b")),
    "stbl",
    "non_scalar"
  )

  # .names_to
  # .input_form != "object"
  stbl::expect_pkg_error_classes(
    tib_vector(
      "x",
      integer(),
      .input_form = "scalar_list",
      .values_to = "val",
      .names_to = "name"
    ),
    "tibblify",
    "tib",
    "names_to_scalar_list"
  )
  # .values_to = NULL
  stbl::expect_pkg_error_classes(
    tib_vector(
      "x",
      integer(),
      .input_form = "object",
      .names_to = "name"
    ),
    "tibblify",
    "tib",
    "names_to_without_values_to"
  )
  # .values_to = .names_to
  stbl::expect_pkg_error_classes(
    tib_vector(
      "x",
      integer(),
      .input_form = "object",
      .values_to = "val",
      .names_to = "val"
    ),
    "tibblify",
    "tib",
    "names_to_equals_values_to"
  )
  stbl::expect_pkg_error_classes(
    tib_vector(
      "x",
      integer(),
      .input_form = "object",
      .values_to = "val",
      .names_to = new.env()
    ),
    "stbl",
    "coerce",
    "character"
  )
  stbl::expect_pkg_error_classes(
    tib_vector(
      "x",
      integer(),
      .input_form = "object",
      .values_to = "val",
      .names_to = c("a", "b")
    ),
    "stbl",
    "non_scalar"
  )
})

test_that("special ptypes are not incorrectly recognized", {
  check_native <- function(.ptype, .class) {
    expect_s3_class(
      tib_scalar("a", .ptype = .ptype),
      c(paste0("tib_scalar_", .class), "tib_scalar", "tib_collector"),
      exact = TRUE
    )

    class(.ptype) <- c("a", class(.ptype))
    expect_s3_class(
      tib_scalar("a", .ptype = .ptype),
      c("tib_scalar", "tib_collector"),
      exact = TRUE
    )
  }

  check_native(logical(), "logical")
  check_native(character(), "character")
  check_native(integer(), "integer")
  check_native(numeric(), "numeric")
  check_native(vctrs::new_date(), "date")
})

test_that("tib_scalar warns for deprecated ptype_inner", {
  skip_on_covr()
  withr::local_options(
    lifecycle_verbosity = "warning"
  )
  expect_warning(
    {
      expect_warning(
        {
          test_result <- tib_scalar("x", ptype = integer())
        },
        "\\.ptype"
      )
    },
    ".ptype_inner"
  )
})

test_that("tib_scalar deals with deprecated ptype_inner", {
  suppressWarnings({
    test_result <- tib_scalar("x", ptype = integer())
  })
  expect_equal(
    test_result$ptype_inner,
    test_result$ptype
  )
})

test_that(".fill arg of tib_vector() is used properly", {
  expect_equal(
    tib_vector("x", character(), .fill = "missing")$fill,
    "missing"
  )
})


test_that(".fill is coerced to .ptype with stbl-style friendliness (#337)", {
  # chr -> int
  expect_equal(tib_scalar("x", integer(), .fill = "1")$fill, 1L)
  # chr -> dbl
  expect_equal(tib_scalar("x", double(), .fill = "1.5")$fill, 1.5)
  # chr -> lgl
  expect_equal(tib_scalar("x", logical(), .fill = "TRUE")$fill, TRUE)
  # int -> dbl
  expect_equal(tib_scalar("x", double(), .fill = 1L)$fill, 1.0)
  # lgl -> int
  expect_equal(tib_scalar("x", integer(), .fill = TRUE)$fill, 1L)

  # tib_vector: chr -> int
  expect_equal(tib_vector("x", integer(), .fill = "1")$fill, 1L)
  # tib_vector: chr -> dbl
  expect_equal(tib_vector("x", double(), .fill = "2.5")$fill, 2.5)
})

test_that(".fill coercion still errors when not losslessly coercible (#337, #340)", {
  skip_if_not_installed("stbl", "0.5.0")
  expect_snapshot({
    # chr that cannot be parsed as int
    (expect_error(tib_scalar("x", integer(), .fill = "a")))
  })
})

test_that("tib_unspecified() creates the expected spec", {
  test_result <- tib_unspecified("x")
  expect_s3_class(
    test_result,
    c("tib_unspecified", "tib_collector")
  )
})

test_that("Unexported predicate functions work as expected", {
  test_unspecified <- tib_unspecified("x")
  test_scalar <- tib_scalar("x", integer())
  test_vector <- tib_vector("x", integer())

  # .is_tib
  expect_false(.is_tib("not a spec"))
  expect_true(.is_tib(test_unspecified))
  expect_true(.is_tib(test_scalar))
  expect_true(.is_tib(test_vector))

  # .is_tib_scalar
  expect_false(.is_tib_scalar(test_vector))
  expect_true(.is_tib_scalar(test_scalar))

  # .is_tib_vector
  expect_false(.is_tib_vector(test_scalar))
  expect_true(.is_tib_vector(test_vector))

  # .is_tib_unspecified
  expect_false(.is_tib_unspecified(test_scalar))
  expect_true(.is_tib_unspecified(test_unspecified))
})

test_that("tib_*() record the names of transform functions (#152)", {
  my_transform <- function(x) x

  expect_identical(
    tib_chr("x", .transform = my_transform)$transform_name,
    "my_transform"
  )
  expect_identical(
    tib_scalar("x", integer(), .transform = my_transform)$transform_name,
    "my_transform"
  )
  expect_identical(
    tib_variant("x", .transform = my_transform)$transform_name,
    "my_transform"
  )

  vec <- tib_int_vec(
    "x",
    .transform = my_transform,
    .elt_transform = my_transform
  )
  expect_identical(vec$transform_name, "my_transform")
  expect_identical(vec$elt_transform_name, "my_transform")

  vec <- tib_vector("x", integer(), .elt_transform = my_transform)
  expect_null(vec$transform_name)
  expect_identical(vec$elt_transform_name, "my_transform")

  variant <- tib_variant("x", .elt_transform = my_transform)
  expect_identical(variant$elt_transform_name, "my_transform")
})

test_that("transform names drop `base::` but keep other packages (#152)", {
  expect_identical(tib_chr("x", .transform = stop)$transform_name, "stop")
  expect_identical(tib_chr("x", .transform = base::stop)$transform_name, "stop")
  expect_identical(
    tib_chr_vec("x", .elt_transform = purrr::map)$elt_transform_name,
    "purrr::map"
  )
})

test_that("anonymous transforms do not get a name (#152)", {
  expect_false("transform_name" %in% names(tib_chr("x", .transform = \(x) x)))
  expect_false("transform_name" %in% names(tib_chr("x", .transform = ~.x)))
  expect_false("transform_name" %in% names(tib_chr("x")))
  fns <- list(f = function(x) x)
  expect_false("transform_name" %in% names(tib_chr("x", .transform = fns$f)))
  expect_false(
    "elt_transform_name" %in%
      names(tib_chr_vec("x", .elt_transform = fns$f))
  )
})

test_that("deprecated `transform` and `elt_transform` record names (#152)", {
  skip_on_covr()
  my_transform <- function(x) x
  lifecycle::expect_deprecated(
    tib_chr("x", transform = my_transform)
  )
  withr::local_options(lifecycle_verbosity = "quiet")
  spec <- tib_chr_vec(
    "x",
    transform = my_transform,
    elt_transform = my_transform
  )
  expect_identical(spec$transform_name, "my_transform")
  expect_identical(spec$elt_transform_name, "my_transform")
})
