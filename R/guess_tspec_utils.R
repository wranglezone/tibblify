#' Convert POSIXlt to POSIXct
#'
#' @inheritParams .shared-params
#' @returns An object of class `POSIXct` if the input is `POSIXlt` (to be in
#'   line with <https://github.com/r-lib/vctrs/issues/1576>), otherwise the
#'   input unchanged.
#' @keywords internal
.cast_posixlt_ptype <- function(x) {
  if (inherits(x, "POSIXlt")) {
    return(vctrs::vec_cast(x, vctrs::new_datetime()))
  }
  x
}

#' Remove empty lists from an object
#'
#' @inheritParams .shared-params
#' @returns The input object with empty lists removed.
#' @keywords internal
.drop_empty_lists <- function(x) {
  # TODO this could be implement in C for performance
  #
  # For performance reasons don't check for every single element if it is an
  # empty list. Instead, only look at the ones with vec size 0.
  empty_flag <- vctrs::list_sizes(x) == 0
  empty_list_flag <- purrr::map_lgl(x[empty_flag], ~ identical(.x, list()))
  empty_flag[empty_flag] <- empty_list_flag
  if (any(empty_flag)) {
    x <- x[!empty_flag]
  }
  x
}

#' Is the object unspecified?
#'
#' @inheritParams .shared-params
#' @returns `TRUE` if the object has class `"vctrs_unspecified"`, `FALSE`
#'   otherwise.
#' @keywords internal
.is_unspecified <- function(x) {
  inherits(x, "vctrs_unspecified")
}

#' Is the object a vector?
#'
#' @inheritParams .shared-params
#' @returns `TRUE` if the object is a non-list vector, `FALSE` otherwise.
#' @keywords internal
.is_vec <- function(x) {
  # `obj_is_vector()` considers `list()` to be a vector but we don't
  vctrs::obj_is_vector(x) && !is.list(x)
}

#' Find the common ptype of a list of objects
#'
#' @inheritParams .shared-params
#' @returns A list with component `has_common_ptype` (`TRUE` if so, `FALSE`
#'   otherwise) and optional components `ptype` (an object representing the
#'   common `ptype`, if there is one).
#' @keywords internal
.get_ptype_common <- function(x, empty_list_unspecified) {
  rlang::try_fetch(
    {
      if (empty_list_unspecified) {
        x <- .drop_empty_lists(x)
      }
      ptype <- vctrs::vec_ptype_common(!!!x)
      list(
        has_common_ptype = TRUE,
        ptype = .cast_posixlt_ptype(ptype)
      )
    },
    vctrs_error_incompatible_type = function(cnd) {
      list(has_common_ptype = FALSE)
    },
    vctrs_error_scalar_type = function(cnd) {
      list(has_common_ptype = FALSE)
    }
  )
}

#' Determine the tib type of an object
#'
#' @param other (`logical(1)`) If `TRUE`, return `"other"` for unrecognized
#'   types rather than throwing an error.
#' @inheritParams .shared-params
#' @returns One of `"df"`, `"list"`, `"vector"`, or `"other"`.
#' @keywords internal
.tib_type_of <- function(x, name, other) {
  if (is.data.frame(x)) {
    "df"
  } else if (vctrs::obj_is_list(x)) {
    "list"
  } else if (vctrs::vec_is(x)) {
    "vector"
  } else {
    if (!other) {
      .tibblify_abort(
        c(
          "Column {name} must be a dataframe, a list, or a vector.",
          x = "Column {name} has classes {.cls class(x)}."
        ),
        c("internal", "unexpected_type"),
        .internal = TRUE
      )
    }
    "other"
  }
}

#' Get the ptype of an object
#'
#' @inheritParams .shared-params
#' @returns The ptype of `x`, with `POSIXlt` coerced to `POSIXct`.
#' @keywords internal
.tib_ptype <- function(x) {
  ptype <- vctrs::vec_ptype(x)
  .cast_posixlt_ptype(ptype)
}

#' Stabilize the flag arguments shared by the `guess_tspec_*()` functions
#'
#' @inheritParams guess_tspec
#' @inheritParams .shared-params
#' @returns (`list`) A list with the stabilized logical scalars
#'   `empty_list_unspecified`, `simplify_list`, and `inform_unspecified`.
#' @keywords internal
.stabilize_guess_flags <- function(
  empty_list_unspecified,
  simplify_list,
  inform_unspecified,
  call
) {
  list(
    empty_list_unspecified = stbl::stabilize_lgl_scalar(
      empty_list_unspecified,
      allow_na = FALSE,
      call = call
    ),
    simplify_list = stbl::stabilize_lgl_scalar(
      simplify_list,
      allow_na = FALSE,
      call = call
    ),
    inform_unspecified = stbl::stabilize_lgl_scalar(
      inform_unspecified,
      allow_na = FALSE,
      call = call
    )
  )
}
