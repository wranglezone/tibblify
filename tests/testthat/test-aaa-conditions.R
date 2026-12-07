test_that(".tibblify_abort() signals a classed error (#388)", {
  stbl::expect_pkg_error_snapshot(
    .tibblify_abort("Something went wrong with {.arg x}.", "test_class"),
    "tibblify",
    "test_class"
  )
})

test_that(".stop_internal() signals a classed internal error (#388)", {
  stbl::expect_pkg_error_snapshot(
    .stop_internal("Something unexpected happened.", "test_class"),
    "tibblify",
    "internal",
    "test_class"
  )
})

test_that(".tibblify_warn() signals a classed warning (#388)", {
  stbl::expect_pkg_warning_snapshot(
    .tibblify_warn("Something looks off with {.arg x}.", "test_class"),
    "tibblify",
    "test_class"
  )
})
