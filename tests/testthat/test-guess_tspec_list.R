test_that("guess_tspec_list errors informatively for empty input", {
  stbl::expect_pkg_error_snapshot(
    guess_tspec_list(list()),
    "tibblify",
    "guess",
    "empty_input"
  )
})

test_that("guess_tspec_list errors informatively for bad objects", {
  # not fully named
  stbl::expect_pkg_error_snapshot(
    guess_tspec_list(list(a = 1, 1)),
    "tibblify",
    "shape",
    "untibblifiable_object"
  )
  # not unique names
  stbl::expect_pkg_error_snapshot(
    guess_tspec_list(list(a = 1, a = 1)),
    "tibblify",
    "shape",
    "untibblifiable_object"
  )
})

test_that("guess_tspec_list dispatches appropriately", {
  skip_if_not_installed("repurrrsive")
  local_mocked_bindings(
    guess_tspec_object_list = function(x, ...) {
      cli::cli_inform("object_list", class = "object_list")
    },
    guess_tspec_object = function(x, ...) {
      cli::cli_inform("object", class = "object")
    }
  )
  # guess_tspec_object()
  read_sample_json("citm_catalog.json") |>
    guess_tspec_list() |>
    expect_message(class = "object")
  read_sample_json("twitter.json") |>
    guess_tspec_list() |>
    expect_message(class = "object")

  # guess_tspec_object_list()
  guess_tspec_list(repurrrsive::discog) |>
    expect_message(class = "object_list")
  guess_tspec_list(repurrrsive::gh_users) |>
    expect_message(class = "object_list")
  read_sample_json("gsoc-2018.json") |>
    guess_tspec_list() |>
    expect_message(class = "object_list")
})
