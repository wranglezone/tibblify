# purrr wraps errors from nested fields, so the original is the parent.
.signal_parent <- function(expr) {
  rlang::cnd_signal(rlang::catch_cnd(expr, "error")$parent)
}

test_that("nice error when combining non-specs (#65)", {
  df_spec <- tspec_df(a = tib_int("a"))
  stbl::expect_pkg_error_snapshot(
    tspec_combine(df_spec, tib_int("a")),
    "tibblify",
    "combine",
    "non_tspec_element"
  )
})

test_that("nice error for unknown spec type (#65)", {
  df_spec <- tspec_df(a = tib_int("a"))
  df_spec$type <- "unknown_type"
  stbl::expect_pkg_error_snapshot(
    tspec_combine(df_spec, df_spec),
    "tibblify",
    "internal",
    "unknown_spec_type"
  )
})

test_that("cannot combine different types of spec (#65)", {
  df_spec <- tspec_df(a = tib_int("a"))
  row_spec <- tspec_row(a = tib_int("a"))
  obj_spec <- tspec_object(a = tib_int("a"))
  stbl::expect_pkg_error_classes(
    tspec_combine(df_spec, row_spec),
    "tibblify",
    "combine",
    "spec_types"
  )
  stbl::expect_pkg_error_classes(
    tspec_combine(df_spec, obj_spec),
    "tibblify",
    "combine",
    "spec_types"
  )
  stbl::expect_pkg_error_classes(
    tspec_combine(row_spec, obj_spec),
    "tibblify",
    "combine",
    "spec_types"
  )
})

test_that("cannot combine different keys", {
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(
      tspec_df(tib_int("a")),
      tspec_df(a = tib_int("b"))
    )),
    "tibblify",
    "combine",
    "keys"
  )
})

test_that("can combine simple spec with itself (#65)", {
  df_spec <- tspec_df(a = tib_int("a"))
  row_spec <- tspec_row(a = tib_int("a"))
  obj_spec <- tspec_object(a = tib_int("a"))
  expect_equal(tspec_combine(df_spec, df_spec), df_spec)
  expect_equal(tspec_combine(row_spec, row_spec), row_spec)
  expect_equal(tspec_combine(obj_spec, obj_spec), obj_spec)
})

test_that("can combine if fields are in different order (#65)", {
  spec_ab <- tspec_df(a = tib_int("a"), b = tib_chr("b"))
  spec_ba <- tspec_df(b = tib_chr("b"), a = tib_int("a"))
  expect_equal(tspec_combine(spec_ab, spec_ba), spec_ab)
  expect_equal(tspec_combine(spec_ba, spec_ab), spec_ba)
})

test_that("can combine empty spec (#65)", {
  spec_empty <- tspec_df()
  expect_equal(tspec_combine(spec_empty, spec_empty), spec_empty)
})

test_that("can combine required (#65)", {
  spec_required <- tspec_df(a = tib_int("a"), b = tib_chr("b"))
  spec_optional <- tspec_df(
    a = tib_int("a", .required = FALSE),
    b = tib_chr("b")
  )
  spec_missing <- tspec_df(b = tib_chr("b"))
  spec_empty <- tspec_df()
  spec_all_optional <- spec_optional
  spec_all_optional$fields$b$required <- FALSE
  expect_equal(tspec_combine(spec_required, spec_optional), spec_optional)
  expect_equal(tspec_combine(spec_required, spec_missing), spec_optional)
  expect_equal(tspec_combine(spec_required, spec_empty), spec_all_optional)
})

test_that("nice error for unknown tib type (#65)", {
  df_spec <- tspec_df(a = tib_int("a"))
  df_spec$fields$a$type <- "unknown_type"
  stbl::expect_pkg_error_snapshot(
    .signal_parent(tspec_combine(df_spec, df_spec)),
    "tibblify",
    "internal",
    "unknown_tib_type"
  )
})

test_that("can combine type (#65)", {
  spec_unspecified <- tspec_df(a = tib_unspecified("a"))
  spec_scalar <- tspec_df(a = tib_int("a"))
  spec_vec <- tspec_df(a = tib_int_vec("a"))
  spec_variant <- tspec_df(a = tib_variant("a"))
  tspec_row <- tspec_df(a = tib_row("a"))
  tspec_df <- tspec_df(a = tib_df("a"))

  expect_equal(
    tspec_combine(spec_unspecified, spec_unspecified),
    spec_unspecified
  )
  expect_equal(tspec_combine(spec_unspecified, spec_scalar), spec_scalar)
  expect_equal(tspec_combine(spec_unspecified, spec_scalar, spec_vec), spec_vec)
  expect_equal(tspec_combine(spec_unspecified, spec_variant), spec_variant)
  expect_equal(tspec_combine(spec_scalar, spec_vec, spec_variant), spec_variant)
  expect_equal(tspec_combine(spec_unspecified, tspec_row), tspec_row)
  expect_equal(tspec_combine(spec_unspecified, tspec_df), tspec_df)
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(tspec_row, spec_scalar)),
    "tibblify",
    "combine",
    "tib_types"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(tspec_row, spec_vec)),
    "tibblify",
    "combine",
    "tib_types"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(tspec_row, tspec_df)),
    "tibblify",
    "combine",
    "tib_types"
  )

  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(tspec_df, spec_scalar)),
    "tibblify",
    "combine",
    "tib_types"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(tspec_df, spec_vec)),
    "tibblify",
    "combine",
    "tib_types"
  )
})

test_that("can combine ptype (#65)", {
  spec_unspecified <- tspec_df(a = tib_unspecified("a"))
  spec_lgl <- tspec_df(a = tib_lgl("a"))
  spec_int <- tspec_df(a = tib_int("a"))
  spec_chr <- tspec_df(a = tib_chr("a"))
  expect_equal(tspec_combine(spec_unspecified, spec_lgl), spec_lgl)
  expect_equal(tspec_combine(spec_unspecified, spec_lgl, spec_int), spec_int)
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_int, spec_chr)),
    "tibblify",
    "combine",
    "ptypes"
  )
})

test_that("can't combine different defaults (#65)", {
  spec_no_default <- tspec_df(a = tib_int("a"))
  spec_default1 <- tspec_df(a = tib_int("a", .fill = 1))
  spec_default2 <- tspec_df(a = tib_int("a", .fill = 2))
  expect_equal(tspec_combine(spec_default1, spec_default1), spec_default1)
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_no_default, spec_default1)),
    "tibblify",
    "combine",
    "fill"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_default1, spec_default2)),
    "tibblify",
    "combine",
    "fill"
  )

  spec_no_default_vec <- tspec_df(a = tib_int_vec("a"))
  spec_default1_vec <- tspec_df(a = tib_int_vec("a", .fill = 1))
  spec_default2_vec <- tspec_df(a = tib_int_vec("a", .fill = 2))
  expect_equal(
    tspec_combine(spec_default1_vec, spec_default1_vec),
    spec_default1_vec
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_no_default_vec, spec_default1_vec)),
    "tibblify",
    "combine",
    "fill"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_default1_vec, spec_default2_vec)),
    "tibblify",
    "combine",
    "fill"
  )
})

test_that("can't combine different transforms (#65)", {
  spec_no_f <- tspec_df(a = tib_int("a"))
  spec_f1 <- tspec_df(a = tib_int("a", .transform = ~.x))
  spec_f2 <- tspec_df(a = tib_int("a", .transform = ~ .x + 1))
  expect_equal(tspec_combine(spec_f1, spec_f1), spec_f1)
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_no_f, spec_f1)),
    "tibblify",
    "combine",
    "transforms"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_f1, spec_f2)),
    "tibblify",
    "combine",
    "transforms"
  )
})

test_that("can't combine different input forms", {
  spec_scalar <- tspec_df(a = tib_int("a"))
  spec_vec <- tspec_df(a = tib_int_vec("a"))
  spec_vec_scalar <- tspec_df(a = tib_int_vec("a", .input_form = "scalar_list"))
  spec_vec_object <- tspec_df(a = tib_int_vec("a", .input_form = "object"))
  expect_equal(tspec_combine(spec_vec_object, spec_vec_object), spec_vec_object)
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_vec, spec_vec_scalar)),
    "tibblify",
    "combine",
    "input_forms"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_vec, spec_vec_object)),
    "tibblify",
    "combine",
    "input_forms"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_vec_scalar, spec_vec_object)),
    "tibblify",
    "combine",
    "input_forms"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec_scalar, spec_vec_object)),
    "tibblify",
    "combine",
    "input_form_scalar"
  )
})

test_that("can't combine different names_to", {
  spec1 <- tspec_df(a = tib_int("a"), .names_to = "name1")
  spec2 <- tspec_df(a = tib_int("a"), .names_to = "name2")
  spec1_df <- tspec_object(a = tib_df("a", .names_to = "name1"))
  spec2_df <- tspec_object(a = tib_df("a", .names_to = "name2"))
  expect_equal(tspec_combine(spec1, spec1), spec1)
  stbl::expect_pkg_error_classes(
    tspec_combine(spec1, spec2),
    "tibblify",
    "combine",
    "names_col"
  )
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec1_df, spec2_df)),
    "tibblify",
    "combine",
    "names_col"
  )
})

test_that("tspec_combine() errors if combined fields share a key (#139)", {
  spec1 <- tspec_df(a = tib_int("x"))
  spec2 <- tspec_df(b = tib_int("x"))
  stbl::expect_pkg_error_snapshot(
    tspec_combine(spec1, spec2),
    "tibblify",
    "spec",
    "duplicate_keys"
  )
})

test_that("tspec_combine() checks keys of nested fields (#139)", {
  # purrr wraps errors from nested fields, so the original is the parent.
  spec1 <- tspec_df(r = tib_row("r", a = tib_int("x")))
  spec2 <- tspec_df(r = tib_row("r", b = tib_int("x")))
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec1, spec2)),
    "tibblify",
    "spec",
    "duplicate_keys"
  )

  spec3 <- tspec_df(r = tib_df("r", a = tib_int("x")))
  spec4 <- tspec_df(r = tib_df("r", b = tib_int("x")))
  stbl::expect_pkg_error_classes(
    .signal_parent(tspec_combine(spec3, spec4)),
    "tibblify",
    "spec",
    "duplicate_keys"
  )
  expect_no_condition(
    tspec_combine(spec3, spec4, .duplicate_keys = "allow")
  )
})

test_that("tspec_combine() respects `.duplicate_keys` (#139)", {
  spec1 <- tspec_row(a = tib_int("x"))
  spec2 <- tspec_row(b = tib_int("x"))
  stbl::expect_pkg_warning_classes(
    out <- tspec_combine(spec1, spec2, .duplicate_keys = "warn"),
    "tibblify",
    "spec",
    "duplicate_keys"
  )
  expect_named(out$fields, c("a", "b"))
  expect_no_condition(
    tspec_combine(spec1, spec2, .duplicate_keys = "allow")
  )
  expect_no_condition(
    tspec_combine(
      tspec_object(a = tib_int("x")),
      tspec_object(b = tib_int("x")),
      .duplicate_keys = "allow"
    )
  )
})

test_that("tspec_combine() still merges fields that share a name (#139)", {
  spec1 <- tspec_df(a = tib_int("a"))
  spec2 <- tspec_df(a = tib_int("a"), b = tib_chr("b"))
  expect_no_condition(tspec_combine(spec1, spec2))
})

test_that("tspec_combine() keeps the name of the transform (#152)", {
  my_transform <- function(x) x
  spec1 <- tspec_df(tib_chr("x", .transform = my_transform))
  spec2 <- tspec_df(tib_chr("x", .transform = my_transform))
  combined <- tspec_combine(spec1, spec2)
  expect_identical(combined$fields$x$transform_name, "my_transform")
})
