#' Rectangle a nested list
#'
#' Transform a nested list into a tibble or a list of objects according to a
#' specification.
#'
#' Fields specifically tagged as [tib_unspecified()] in the `spec` (or guessed
#' as such) will be handled according to the `unspecified` argument. Fields that
#' are present in `x` but not mentioned in the `spec` are ignored.
#'
#' @param x (`list`) A nested list.
#' @param spec (`tspec`) A specification of how to convert `x`. Generated with
#'   [tspec_df()], [tspec_row()], [tspec_object()], [tspec_recursive()], or
#'   [guess_tspec()]. If `spec` is `NULL` (the default), `guess_tspec(x,
#'   inform_unspecified = TRUE)` will be used to guess the `spec`.
#' @param unspecified (`character(1)`) What to do with [tib_unspecified()]
#'   fields. Can be one of
#'   * `"error"`: Throw an error.
#'   * `"inform"`: Inform the user then parse as with [tib_variant()].
#'   * `"drop"`: Do not parse these fields.
#'   * `"list"`: Parse unspecified fields into lists as with [tib_variant()].
#' @returns Either a tibble or a list, depending on the specification.
#' @seealso Use [`untibblify()`] to undo the result of `tibblify()`.
#' @export
#'
#' @examples
#' # List of Objects -----------------------------------------------------------
#' x <- list(
#'   list(id = 1, name = "Tyrion Lannister"),
#'   list(id = 2, name = "Victarion Greyjoy")
#' )
#' tibblify(x)
#'
#' # Provide a specification
#' spec <- tspec_df(
#'   id = tib_int("id"),
#'   name = tib_chr("name")
#' )
#' tibblify(x, spec)
#'
#' # Object --------------------------------------------------------------------
#' # Provide a specification for a single object
#' tibblify(x[[1]], tspec_object(spec))
#'
#' # Recursive Trees -----------------------------------------------------------
#' x <- list(
#'   list(
#'     id = 1,
#'     name = "a",
#'     children = list(
#'       list(id = 11, name = "aa"),
#'       list(id = 12, name = "ab", children = list(
#'         list(id = 121, name = "aba")
#'       ))
#'     ))
#' )
#' spec <- tspec_recursive(
#'   tib_int("id"),
#'   tib_chr("name"),
#'   .children = "children"
#' )
#' out <- tibblify(x, spec)
#' out
#' out$children
#' out$children[[1]]$children[[2]]
tibblify <- function(x, spec = NULL, unspecified = NULL) {
  withr::local_collate("C")

  if (is.null(spec)) {
    spec <- guess_tspec(x, inform_unspecified = TRUE)
    unspecified <- unspecified %||% "list"
  }

  .check_tspec(spec)

  spec_org <- spec <- .spec_prep_unspecified(spec, unspecified)
  spec <- .spec_prep(spec)
  spec$rowmajor <- spec$input_form == "rowmajor"

  out <- .try_tibblify_impl(x, spec)

  if (inherits(spec_org, "tspec_object")) {
    out <- purrr::map2(spec_org$fields, out, .finalize_tspec_object)
    class(out) <- "tibblify_object"
  }

  out <- .set_spec(out, spec_org)
  attr(out, "waldo_opts") <- list(ignore_attr = c("tib_spec", "waldo_opts"))
  out
}

#' Tibblify implementation with error handling
#'
#' @inheritParams tibblify
#' @inheritParams .shared-params
#' @returns Either a tibble or a list, depending on the specification.
#' @keywords internal
.try_tibblify_impl <- function(x, spec, call = caller_env()) {
  path <- list(depth = 0, path_elts = list())
  rlang::try_fetch(
    .tibblify_impl(x, spec, path),
    error = function(cnd) {
      if (inherits(cnd, "tibblify-error-parse-transform")) {
        path_str <- .path_to_string(path)
        transform_arg <- cnd$transform_arg
        .tibblify_abort(
          "Problem while applying {.arg {transform_arg}} to {.arg {path_str}}",
          c("parse", "transform"),
          parent = cnd$parent,
          call = call,
          message_env = current_env()
        )
      }
      if (inherits(cnd, "tibblify-error")) {
        cnd$call <- call
        rlang::cnd_signal(cnd)
      }
      path_str <- .path_to_string(path)
      .tibblify_abort(
        "Problem while tibblifying {.arg {path_str}}",
        c("parse", "problem"),
        parent = cnd,
        call = call,
        message_env = current_env()
      )
    }
  )
}

#' Apply a transform function, classing any error
#'
#' Called from C. Errors from `.transform` are caught and re-thrown with a
#' class so they can be handled like any other tibblify error.
#'
#' @param value The value to transform.
#' @param transform (`function`) The transform function.
#' @param arg (`character(1)`) The name of the argument that supplied
#'   `transform`, either ".transform" or ".elt_transform".
#' @inheritParams .shared-params
#' @returns The transformed value.
#' @keywords internal
.apply_transform <- function(
  value,
  transform,
  arg = ".transform",
  transform_name = NULL
) {
  rlang::try_fetch(
    transform(value),
    error = function(cnd) {
      # Errors signaled directly by `transform` (e.g., `.transform = stop`)
      # would otherwise report our internal plumbing as their call.
      if (.is_transform_plumbing_call(cnd$call)) {
        cnd$call <- .transform_call(transform, arg, transform_name)
      }
      .tibblify_abort(
        "{.arg {arg}} failed.",
        c("parse", "transform"),
        parent = cnd,
        transform_arg = arg
      )
    }
  )
}

#' Is a call part of the internal transform machinery?
#'
#' @param call (`call` or `NULL`) The call of a condition.
#' @returns (`logical(1)`)
#' @keywords internal
.is_transform_plumbing_call <- function(call) {
  rlang::is_call(call) &&
    rlang::is_symbol(call[[1]]) &&
    rlang::as_string(call[[1]]) %in%
      c("transform", "withCallingHandlers", "try_fetch", ".handleSimpleError")
}

#' Build a call that represents a transform function
#'
#' @inheritParams .apply_transform
#' @returns A call using the recorded name of `transform`. If the spec has no
#'   name, a name found by searching the function's environment and the global
#'   environment is used. Otherwise `arg()`.
#' @keywords internal
.transform_call <- function(
  transform,
  arg = ".transform",
  transform_name = NULL
) {
  fn_name <- transform_name %||% .find_fn_name(transform) %||% arg
  # Names like `purrr::map` must become a call to `::`, not a symbol.
  if (grepl("::", fn_name, fixed = TRUE)) {
    return(rlang::call2(rlang::parse_expr(fn_name)))
  }
  rlang::call2(rlang::sym(fn_name))
}

#' Find the name of a function
#'
#' @param fn (`function`) The function to find.
#' @returns (`character(1)` or `NULL`) The name, or `NULL` if it is anonymous.
#' @keywords internal
.find_fn_name <- function(fn) {
  envs <- list(rlang::fn_env(fn), globalenv())
  for (env in envs) {
    if (!is.environment(env)) {
      next
    }
    for (nm in ls(env, all.names = TRUE)) {
      if (identical(env[[nm]], fn)) {
        return(nm)
      }
    }
  }
  NULL
}

#' Tibblify implementation
#'
#' @inheritParams tibblify
#' @param path (`list`) The current path in the data structure.
#' @returns Either a tibble or a list, depending on the specification.
#' @keywords internal
.tibblify_impl <- function(x, spec, path) {
  .Call(ffi_tibblify, x, spec, path)
}

#' Examine the column specification
#'
#' @param x (`data.frame`) The data frame to extract a spec from.
#'
#' @export
#' @returns A tibblify specification as returned by [tspec_df()], [tspec_row()],
#'   [tspec_object()], or [tspec_recursive()].
#' @examples
#' df <- tibblify(list(list(x = 1, y = "a"), list(x = 2)))
#' get_spec(df)
get_spec <- function(x) {
  attr(x, "tib_spec")
}
