test_that("field_to_tspec_df works with tib_df field (#346)", {
  spec <- tspec_df(
    tib_int("id"),
    tib_df(
      "address",
      tib_chr("street"),
      tib_chr("city")
    )
  )

  expect_equal(
    field_to_tspec_df(spec, "address"),
    tspec_df(
      tib_chr("street"),
      tib_chr("city")
    )
  )
})

test_that("field_to_tspec_df works with tib_row field (#346)", {
  spec <- tspec_df(
    tib_row("loc", tib_dbl("lat"), tib_dbl("lng"))
  )

  expect_equal(
    field_to_tspec_df(spec, "loc"),
    tspec_df(tib_dbl("lat"), tib_dbl("lng"))
  )
})

test_that("field_to_tspec_df works with tib_recursive field (#346)", {
  spec <- tspec_df(
    tib_recursive("nodes", tib_chr("label"), .children = "nodes")
  )

  expect_equal(
    field_to_tspec_df(spec, "nodes"),
    tspec_df(tib_chr("label"))
  )
})

test_that("field_to_tspec_df preserves .names_to from tib_df (#346)", {
  spec <- tspec_df(
    tib_df(
      "items",
      .names_to = "name",
      tib_int("value")
    )
  )

  expect_equal(
    field_to_tspec_df(spec, "items"),
    tspec_df(
      tib_int("value"),
      .names_to = "name"
    )
  )
})

test_that("field_to_tspec_row works with tib_row field (#346)", {
  spec <- tspec_df(
    tib_row(
      "location",
      tib_dbl("lat"),
      tib_dbl("lng")
    )
  )

  expect_equal(
    field_to_tspec_row(spec, "location"),
    tspec_row(
      tib_dbl("lat"),
      tib_dbl("lng")
    )
  )
})

test_that("field_to_tspec_row works with tib_df field (#346)", {
  spec <- tspec_df(
    tib_df("items", tib_chr("name"))
  )

  expect_equal(
    field_to_tspec_row(spec, "items"),
    tspec_row(tib_chr("name"))
  )
})

test_that("field_to_tspec_row works with tib_recursive field (#346)", {
  spec <- tspec_df(
    tib_recursive("nodes", tib_chr("label"), .children = "nodes")
  )

  expect_equal(
    field_to_tspec_row(spec, "nodes"),
    tspec_row(tib_chr("label"))
  )
})

test_that("field_to_tspec_recursive works (#346)", {
  spec <- tspec_df(
    tib_int("id"),
    tib_recursive(
      "children",
      tib_chr("name"),
      .children = "children"
    )
  )

  expect_equal(
    field_to_tspec_recursive(spec, "children"),
    tspec_recursive(
      tib_chr("name"),
      .children = "children"
    )
  )
})

test_that("field_to_tspec_recursive preserves .children_to (#346)", {
  spec <- tspec_df(
    tib_recursive(
      "nodes",
      tib_chr("label"),
      .children = "nodes",
      .children_to = "kids"
    )
  )

  expect_equal(
    field_to_tspec_recursive(spec, "nodes"),
    tspec_recursive(
      tib_chr("label"),
      .children = "nodes",
      .children_to = "kids"
    )
  )
})

test_that("field_to_tspec dispatches on tib_df (#346)", {
  spec <- tspec_df(
    tib_df("items", tib_chr("name"))
  )
  expect_equal(field_to_tspec(spec, "items"), field_to_tspec_df(spec, "items"))
})

test_that("field_to_tspec dispatches on tib_row (#346)", {
  spec <- tspec_df(
    tib_row("loc", tib_dbl("x"))
  )
  expect_equal(field_to_tspec(spec, "loc"), field_to_tspec_row(spec, "loc"))
})

test_that("field_to_tspec dispatches on tib_recursive (#346)", {
  spec <- tspec_df(
    tib_recursive("nodes", tib_chr("label"), .children = "nodes")
  )
  expect_equal(
    field_to_tspec(spec, "nodes"),
    field_to_tspec_recursive(spec, "nodes")
  )
})

test_that("field_to_tspec errors on non-nested field types (#346)", {
  stbl::expect_pkg_error_classes(
    field_to_tspec(tspec_df(tib_int("id")), "id"),
    "tibblify",
    "tspec",
    "wrong_field_type"
  )
  stbl::expect_pkg_error_classes(
    field_to_tspec_df(tspec_df(tib_int("id")), "id"),
    "tibblify",
    "tspec",
    "wrong_field_type"
  )
})

test_that("field_to_tspec_row errors on non-nested field type (#346)", {
  stbl::expect_pkg_error_classes(
    field_to_tspec_row(tspec_df(tib_int("id")), "id"),
    "tibblify",
    "tspec",
    "wrong_field_type"
  )
})

test_that("field_to_tspec_recursive errors on non-recursive field type (#346)", {
  stbl::expect_pkg_error_classes(
    field_to_tspec_recursive(tspec_df(tib_int("id")), "id"),
    "tibblify",
    "tspec",
    "wrong_field_type"
  )
})

test_that("field_to_tspec_recursive errors on tib_row (#346)", {
  spec <- tspec_df(tib_row("loc", tib_dbl("x")))
  stbl::expect_pkg_error_classes(
    field_to_tspec_recursive(spec, "loc"),
    "tibblify",
    "tspec",
    "wrong_field_type"
  )
})

test_that("field_to_tspec errors if field doesn't exist (#346)", {
  spec <- tspec_df(tib_int("id"))
  for (fn in list(
    field_to_tspec,
    field_to_tspec_df,
    field_to_tspec_row,
    field_to_tspec_recursive
  )) {
    stbl::expect_pkg_error_classes(
      fn(spec, "missing"),
      "tibblify",
      "tspec",
      "missing_field"
    )
  }
})

test_that("field_to_tspec errors if spec is not a tspec (#346)", {
  for (fn in list(
    field_to_tspec,
    field_to_tspec_df,
    field_to_tspec_row,
    field_to_tspec_recursive
  )) {
    stbl::expect_pkg_error_classes(
      fn(list(), "x"),
      "tibblify",
      "tspec",
      "non_tspec"
    )
  }
})

test_that("field_to_tspec errors if spec has no fields (#262)", {
  stbl::expect_pkg_error_classes(
    field_to_tspec(tspec_df(), "x"),
    "tibblify",
    "tspec",
    "missing_field"
  )
})

test_that("field_to_tspec errors if name isn't a single string (#262)", {
  spec <- tspec_df(tib_df("a", tib_int("x")))
  stbl::expect_pkg_error_classes(
    field_to_tspec(spec, c("a", "b")),
    "stbl",
    "non_scalar"
  )
  stbl::expect_pkg_error_classes(
    field_to_tspec(spec, NA_character_),
    "stbl",
    "bad_na"
  )
})

test_that("field_to_tspec missing field message is stable (#262)", {
  stbl::expect_pkg_error_snapshot(
    field_to_tspec(tspec_df(tib_int("id")), "missing"),
    "tibblify",
    "tspec",
    "missing_field"
  )
})
