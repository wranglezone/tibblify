#' Validate that an input is a list
#'
#' @param ... Additional arguments passed to [rlang::stop_input_type()].
#' @inheritParams .shared-params
#' @returns `NULL` (invisibly) if valid; otherwise throws an error.
#' @keywords internal
.check_list <- function(
  x,
  ...,
  allow_null = FALSE,
  arg = caller_arg(x),
  call = caller_env()
) {
  if (!missing(x)) {
    if (vctrs::obj_is_list(x)) {
      return(invisible(NULL))
    }
    if (allow_null && is.null(x)) {
      return(invisible(NULL))
    }
    stop_input_type(
      x,
      c("a list"),
      ...,
      allow_na = FALSE,
      allow_null = allow_null,
      arg = arg,
      call = call
    )
  }
  arg <- rlang::try_fetch(force(x), error = function(e) "x")
  .stop_arg_missing(arg, call = call)
}

#' Validate that arguments are different
#'
#' @param arg (`any`) The value to compare against `...`.
#' @param ... Other arguments that `arg` must differ from.
#' @param arg_name (`character(1)`) The argument name shown in error messages.
#' @inheritParams .shared-params
#' @returns `arg` (invisibly). Throws an error if any values are identical.
#' @keywords internal
.check_arg_different <- function(
  arg,
  ...,
  arg_name = caller_arg(arg),
  call = caller_env()
) {
  if (!is.null(arg)) {
    other_args <- rlang::dots_list(..., .named = TRUE)
    for (i in seq_along(other_args)) {
      if (identical(arg, other_args[[i]])) {
        other_arg_nm <- names(other_args)[[i]]
        .tibblify_abort(
          "{.arg {arg_name}} must be different from {.arg {other_arg_nm}}.",
          c("arg", "same_value"),
          call = call,
          message_env = current_env()
        )
      }
    }
  }
  return(arg)
}

#' Map to a character vector
#'
#' @param .f (`function`) Function to apply to each element of `x`.
#' @param ... Additional arguments passed to `.f`.
#' @inheritParams .shared-params
#' @returns (`character`) The mapped character vector.
#' @keywords internal
.compat_map_chr <- function(x, .f, ...) {
  purrr::map_vec(x, .f, ..., .ptype = character())
}

#' Check whether input is an http(s) URL string
#'
#' @inheritParams .shared-params
#' @returns (`logical(1)`) `TRUE` for scalar strings starting with `http://` or
#'   `https://`, `FALSE` otherwise.
#' @keywords internal
.is_url_string <- function(x, arg = caller_arg(x), call = caller_env()) {
  rlang::is_scalar_character(x) && grepl("^https?://", x)
}

#' Convert a path object to a printable string
#'
#' @inheritParams .shared-params
#' @returns (`character(1)`) A string path such as `"x$a[[1]]"`.
#' @keywords internal
.path_to_string <- function(path) {
  depth <- path[[1]] + 1L
  if (depth == 0) {
    return("x")
  }
  path_elts <- path[[2]]
  path_elements <- .compat_map_chr(
    path_elts[1:depth],
    .element_subset_string
  )
  paste0("x", paste0(path_elements, collapse = ""))
}

#' Convert a path element to a subset string
#'
#' @inheritParams .shared-params
#' @returns A string representing a subset operation for the given path element,
#'   such as `"$a"` or `"[[1]]"`.
#' @keywords internal
.element_subset_string <- function(elt) {
  if (is.character(elt)) {
    paste0("$", elt)
  } else {
    paste0("[[", elt + 1, "]]")
  }
}

#' Error for missing required field
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_required <- function(path) {
  n <- path[[1]] + 1L
  path_elts <- path[[2]]
  path[[1]] <- path[[1]] - 1L
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      "Field {.field {path_elts[[n]]}} is required but does not exist in {.arg {path_str}}.",
      i = "Use {.code required = FALSE} if the field is optional."
    ),
    c("parse", "required")
  )
}

#' Error for non-scalar field
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_scalar <- function(path, size_act) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      "{.arg {path_str}} must have size {.val {1}}, not size {.val {size_act}}.",
      i = "You specified that the field is a scalar.",
      i = "Use {.fn tib_vector} if the field is a vector instead."
    ),
    c("parse", "not_scalar")
  )
}

#' Error for duplicate names
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_duplicate_name <- function(path, name) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      "The names of an object must be unique.",
      x = "{.arg {path_str}} has the duplicated name {.val {name}}."
    ),
    c("parse", "duplicate_name")
  )
}

#' Error for empty names
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_empty_name <- function(path, index) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      "The names of an object can't be empty.",
      x = "{.arg {path_str}} has an empty name at location {index + 1}."
    ),
    c("parse", "empty_name")
  )
}

#' Error for unnamed object
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_names_is_null <- function(path) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      "An object must be named.",
      x = "{.arg {path_str}} is not named."
    ),
    c("parse", "names_is_null")
  )
}

#' Error for unnamed object vector
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_object_vector_names_is_null <- function(path) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      'A vector must be a named list for {.code input_form = "object."}',
      x = "{.arg {path_str}} is not named."
    ),
    c("parse", "object_vector_names_is_null")
  )
}

#' Error for non-list vector element
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_vector_non_list_element <- function(path, input_form, x) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    c(
      "{.arg {path_str}} must be a list, not {obj_type_friendly(x)}.",
      x = '{.code input_form = "{input_form}"} can only parse lists.',
      i = 'Use `input_form = "vector"` (the default) if the field is already a vector.'
    ),
    c("parse", "vector_non_list_element")
  )
}

#' Error for wrong-sized vector element
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_vector_wrong_size_element <- function(path, input_form, x) {
  path_str <- .path_to_string(path)
  sizes <- vctrs::list_sizes(x)
  idx <- which(sizes != 1 & !vctrs::vec_detect_missing(x))
  if (input_form == "scalar_list") {
    desc <- "a list of scalars"
  } else {
    desc <- "an object"
  }
  .tibblify_abort(
    c(
      "{.arg {path_str}} is not {desc}.",
      x = "Element {.field {idx}} must have size {.val {1}}, not size {.val {sizes[idx]}}."
    ),
    c("parse", "vector_wrong_size_element")
  )
}

#' Error for NULL in colmajor fields
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_colmajor_null <- function(path) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    "Field {.field {path_str}} must not be {.val NULL}.",
    c("parse", "colmajor_null")
  )
}

#' Error for inconsistent colmajor field sizes
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_colmajor_wrong_size_element <- function(
  path,
  size_act,
  path_exp,
  size_exp
) {
  path_str <- .path_to_string(path)
  path_str_exp <- .path_to_string(path_exp)
  .tibblify_abort(
    c(
      "Not all fields of {.arg x} have the same size.",
      x = "Field {.field {path_str}} has size {.val {size_act}}.",
      x = "Field {.field {path_str_exp}} has size {.val {size_exp}}."
    ),
    c("parse", "colmajor_wrong_size")
  )
}

#' Error for non-list element
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_non_list_element <- function(path, x) {
  path_str <- .path_to_string(path)
  .tibblify_abort(
    "{.arg {path_str}} must be a list, not {obj_type_friendly(x)}.",
    c("parse", "non_list_element")
  )
}

#' Error for a non-list argument in C code
#'
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_non_list <- function() {
  .tibblify_abort(
    "{.arg x} is not a list.",
    c("shape", "non_list")
  )
}

#' Error for an unexpected state in C code
#'
#' @param message (`character(1)`) The message from the C code. Displayed
#'   literally.
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_internal_c <- function(message) {
  .stop_internal(
    "{message}",
    "c_code",
    message_env = current_env()
  )
}

#' Error for a missing argument
#'
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_arg_missing <- function(arg, call = caller_env()) {
  .tibblify_abort(
    c(
      "Argument {.arg {arg}} is missing, with no default.",
      i = "Did you forget to provide a value for {.arg {arg}}?",
      i = "Since this argument is missing, we may have lost the name of the arg."
    ),
    c("arg", "missing"),
    call = call,
    message_env = current_env()
  )
}

#' Validate that an input is a tibblify spec
#'
#' @inheritParams .shared-params
#' @returns `spec` (invisibly) if valid; otherwise throws an error.
#' @keywords internal
.check_tspec <- function(spec, arg = caller_arg(spec), call = caller_env()) {
  if (!.is_tspec(spec)) {
    friendly_type <- obj_type_friendly(spec)
    .tibblify_abort(
      "{.arg {arg}} must be a tibblify spec, not {friendly_type}.",
      c("tspec", "non_tspec"),
      call = call,
      message_env = current_env()
    )
  }
  invisible(spec)
}

#' Flatten a list to a vector
#'
#' @inheritParams .shared-params
#' @returns A vector with elements from `x`.
#' @keywords internal
.vec_flatten <- function(x, ptype, name_spec = zap()) {
  vctrs::list_unchop(x, ptype = ptype, name_spec = name_spec)
}

#' Wrap indexed purrr errors with context
#'
#' @inheritParams .tibblify_abort
#' @inheritParams .shared-params
#' @returns The evaluated result of `expr`, or an error with added context.
#' @keywords internal
.with_indexed_errors <- function(
  expr,
  message,
  subclass,
  error_call = caller_env(),
  env = caller_env()
) {
  rlang::try_fetch(
    expr,
    purrr_error_indexed = function(cnd) {
      msg_env <- rlang::new_environment(list(cnd = cnd), parent = env)
      .tibblify_abort(
        message,
        subclass,
        call = error_call,
        parent = cnd$parent,
        message_env = msg_env
      )
    }
  )
}

#' Cast a fill value using stbl-style friendlier coercion
#'
#' @param fill The fill value to coerce.
#' @param ptype The target prototype.
#' @param ptype_arg Argument name for the ptype, used in error messages.
#' @inheritParams .shared-params
#' @returns The coerced fill value.
#' @keywords internal
.cast_fill <- function(fill, ptype, ptype_arg = NULL, call = caller_env()) {
  stbl::to(
    fill,
    ptype,
    x_arg = ".fill",
    to_arg = ptype_arg %||% "ptype",
    call = call
  )
}
