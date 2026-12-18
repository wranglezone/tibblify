# documentation ----------------------------------------------------------------

#' Create a field specification
#'
#' Use the `tib_*()` functions to specify how to process the fields of an
#' object.
#'
#' @param ... These dots are for future extensions and must be empty.
#' @inheritParams .shared-params-tib
#' @inheritParams .shared-params
#'
#' @details There are five families of `tib_*()` functions:
#'
#' * `tib_scalar(.ptype)`: Cast each instance of the field to a length-one
#'   vector of type `.ptype`. Inside [tspec_df()], this results in a column of
#'   the specified `.ptype`.
#' * `tib_vector(.ptype)`: Cast each instance of the field to an arbitrary
#'   length vector of type `.ptype`. Inside [tspec_df()], this results in a list
#'   column of vectors of the specified `.ptype`.
#' * `tib_variant()`: Cast each instance of the field to a list. Inside
#'   [tspec_df()], this results in a list column of lists.
#' * `tib_row()`: Cast each instance of the field to a 1-row tibble. Inside
#'   [tspec_df()], this results in a list column of 1-row tibbles.
#' * `tib_df()`: Cast each instance of the field to a tibble. Inside
#'   [tspec_df()], this results in a list column of tibbles (each of which can
#'   have multiple rows).
#'
#'   There are some special shortcuts of `tib_scalar()` and `tib_vector()` for
#'   the most common prototypes:
#'
#' * `logical()`: `tib_lgl()` and `tib_lgl_vec()`
#' * `integer()`: `tib_int()` and `tib_int_vec()`
#' * `double()`: `tib_dbl()` and `tib_dbl_vec()`
#' * `character()`: `tib_chr()` and `tib_chr_vec()`
#' * `Date`: `tib_date()` and `tib_date_vec()`
#'
#'   Further, there are special shortcuts for dates encoded as character:
#'   `tib_chr_date()` and `tib_chr_date_vec()`.
#'
#'   There are two other `tib_*()` functions for special cases:
#'
#' * `tib_recursive()`: Cast each instance of the field to a tibble, within
#'   which columns can themselves contain the same sorts of tibble, etc. Inside
#'   [tspec_df()], this results in a list column of tibbles, each row of which
#'   can itself contain a tibble, etc. This is intended for structures such as a
#'   directory tree.
#' * `tib_unspecified()`: Tag a field in the object as unspecified. The
#'   `unspecified` argument of [tibblify()] controls how such fields are
#'   handled. If you are constructing a specification manually (as opposed to
#'   using [guess_tspec()]), you should most likely specify such columns with
#'   `tib_variant()`, or leave them out of the spec entirely.
#'
#' @returns A tibblify field collector. This specification can be used with
#'   [tspec_df()] or another `tspec_*()` function to specify how to process an
#'   object.
#' @name tib_spec
#'
#' @examples
#' tib_int("int")
#' tib_int("int", .required = FALSE, .fill = 0)
#'
#' # This is essentially how `tib_chr_date()` is implemented.
#' tib_scalar(
#'   "date",
#'   Sys.Date(),
#'   .ptype_inner = character(),
#'   .transform = function(x) {
#'     stbl::to_date(x, accepted_datetime_formats = "%Y-%m-%d")
#'   }
#' )
#'
#' tib_df(
#'   "data",
#'   .names_to = "id",
#'   age = tib_int("age"),
#'   name = tib_chr("name")
#' )
NULL

# tib_collector ----------------------------------------------------------------

#' Create a tib collector
#'
#' @param .type (`character(1)`) The type of the collector.
#' @param .class (`character` or `NULL`) Additional classes for the collector.
#' @inheritParams .shared-params
#' @returns (`tib_collector`) A tibblify collector.
#' @keywords internal
.tib_collector <- function(
  .key,
  .type,
  ...,
  .required = TRUE,
  .class = NULL,
  .transform = NULL,
  .elt_transform = NULL,
  .transform_name = NULL,
  .elt_transform_name = NULL,
  .call = caller_env()
) {
  .key <- stbl::stabilize_chr(
    .key,
    allow_null = FALSE,
    allow_na = FALSE,
    min_size = 1L,
    min_characters = 1L,
    x_arg = ".key",
    call = .call
  )
  .required <- stbl::stabilize_lgl_scalar(
    .required,
    allow_na = FALSE,
    call = .call
  )

  out <- list(
    type = .type,
    key = .key,
    required = .required,
    transform = .prep_transform(.transform, .call),
    elt_transform = .prep_transform(
      .elt_transform,
      .call,
      arg = ".elt_transform"
    ),
    ...
  )
  # Assign these separately so that only names that were resolved are stored.
  out$.transform_name <- .transform_name
  out$.elt_transform_name <- .elt_transform_name

  # We don't want to maintain dotted names past here.
  names(out) <- sub("^\\.", "", names(out))
  .class <- .choose_native_ptype(out$ptype, .class, out)
  class(out) <- unique(c(.class, paste0("tib_", .type), "tib_collector"))

  out
}

#' Choose native ptype class
#'
#' @param .fields (`list`) The fields list.
#' @inheritParams .tib_collector
#' @inheritParams .shared-params
#' @returns (`character` or `NULL`) The native ptype class name.
#' @keywords internal
.choose_native_ptype <- function(.ptype, .class, .fields) {
  if (!is.null(.class)) {
    return(.class)
  }
  cls <- tolower(class(.ptype))
  if (
    isTRUE(.fields$type %in% c("scalar", "vector")) &&
      length(cls) == 1 &&
      cls %in% c("logical", "integer", "numeric", "character", "date")
  ) {
    return(glue::glue("tib_{.fields$type}_{cls}"))
  }
  return(NULL)
}

#' Prepare transform function
#'
#' @param f (`function` or `NULL`) The function to prepare.
#' @param arg (`character(1)`) The argument name.
#' @inheritParams .shared-params
#' @returns (`function` or `NULL`) The prepared function.
#' @keywords internal
.prep_transform <- function(f, .call, arg = ".transform") {
  if (is.null(f)) {
    return(f)
  }
  rlang::as_function(f, arg = arg, call = .call)
}

#' Get the name of a function argument
#'
#' Resolves the name of the function supplied to a (possibly deprecated)
#' argument, so it can be stored in the spec and used in error messages.
#'
#' @param good (`function`, `formula`, or `NULL`) The current argument. Pass
#'   it with `{{ }}` so its expression is preserved.
#' @param bad (`function`, `formula`, `NULL`, or `deprecated()`) The deprecated
#'   argument. Pass it with `{{ }}`.
#' @returns (`character(1)` or `NULL`) The function's name, if there is one.
#' @keywords internal
.arg_fn_name <- function(good, bad) {
  # Forcing an argument loses its expression, so don't check `is_present()`.
  # An absent `deprecated()` argument has no name.
  .fn_name({{ bad }}) %||% .fn_name({{ good }})
}

#' Get the name of a function from the expression that supplied it
#'
#' @param f (`function`) A function, passed with `{{ }}`.
#' @returns (`character(1)` or `NULL`) The name of `f`, with any `base::`
#'   prefix removed. `NULL` if `f` is not a function or is anonymous.
#' @keywords internal
.fn_name <- function(f) {
  # `to_chr()` must see `f` before anything forces it, or the expression that
  # supplied `f` is lost. It errors for anonymous functions.
  fn_name <- rlang::try_fetch(
    {
      fn_name <- stbl::to_chr_scalar({{ f }}, coerce_function = TRUE)
      if (is.function(f)) fn_name
    },
    error = function(cnd) NULL
  )
  # `NULL` (or anything else without a single name) has no name to record.
  if (length(fn_name) != 1L) {
    return(NULL)
  }
  sub("^base::", "", fn_name)
}

#' Check if object is a tib collector
#'
#' @inheritParams .shared-params
#' @returns (`logical(1)`) `TRUE` if `x` is a `tib_collector`.
#' @keywords internal
.is_tib <- function(x) {
  inherits(x, "tib_collector")
}

# tib_scalar -------------------------------------------------------------------

#' @rdname tib_spec
#' @export
tib_scalar <- function(
  .key,
  .ptype,
  ...,
  .required = TRUE,
  .fill = NULL,
  .ptype_inner = .ptype,
  .transform = NULL,
  key = deprecated(),
  ptype = deprecated(),
  required = deprecated(),
  fill = deprecated(),
  ptype_inner = deprecated(),
  transform = deprecated()
) {
  rlang::check_dots_empty()
  .key <- .deprecate_arg(.key, key)
  # Previously ptype_inner would have been auto-filled from ptype, so resolve
  # that.
  if (lifecycle::is_present(ptype) && !lifecycle::is_present(ptype_inner)) {
    ptype_inner <- ptype
  }
  .ptype <- .deprecate_arg(.ptype, ptype)
  .required <- .deprecate_arg(.required, required)
  .fill <- .deprecate_arg(.fill, fill)
  .ptype_inner <- .deprecate_arg(
    .ptype_inner,
    ptype_inner,
    "tib_scalar"
  )
  .transform_name <- .arg_fn_name({{ .transform }}, {{ transform }})
  .transform <- .deprecate_arg(.transform, transform)

  .tib_scalar_impl(
    .key = .key,
    .required = .required,
    .ptype = .ptype,
    .ptype_inner = .ptype_inner,
    .fill = .fill,
    .transform = .transform,
    .transform_name = .transform_name
  )
}

#' Implementation of tib_scalar
#'
#' @inheritParams .tib_collector
#' @inheritParams .shared-params
#' @returns (`tib_scalar`) A tibblify scalar collector.
#' @keywords internal
.tib_scalar_impl <- function(
  .key,
  .ptype,
  ...,
  .required = TRUE,
  .fill = vctrs::vec_init(.ptype_inner),
  .ptype_inner = .ptype,
  .transform = NULL,
  .transform_name = NULL,
  .class = NULL,
  .call = caller_env()
) {
  .ptype <- vctrs::vec_ptype(.ptype, x_arg = ".ptype", call = .call)
  .ptype_inner <- vctrs::vec_ptype(
    .ptype_inner,
    x_arg = ".ptype_inner",
    call = .call
  )
  if (is.null(.fill)) {
    .fill <- vctrs::vec_init(.ptype_inner)
  } else {
    # stbl has no generic size check for arbitrary ptypes.
    vctrs::obj_check_vector(.fill, call = .call)
    vctrs::vec_check_size(.fill, size = 1L, call = .call)
    .fill <- .cast_fill(
      .fill,
      .ptype_inner,
      ptype_arg = ".ptype_inner",
      call = .call
    )
  }

  .tib_collector(
    .key = .key,
    .type = "scalar",
    .required = .required,
    .ptype = .ptype,
    .ptype_inner = .ptype_inner,
    .fill = .fill,
    .transform = .transform,
    .transform_name = .transform_name,
    ...,
    .class = .class,
    .call = .call
  )
}

#' Check if object is a tib scalar
#'
#' @inheritParams .shared-params
#' @returns (`logical(1)`) `TRUE` if `x` is a `tib_scalar`.
#' @keywords internal
.is_tib_scalar <- function(x) {
  inherits(x, "tib_scalar")
}

# tib_vector -------------------------------------------------------------------

#' @rdname tib_spec
#' @export
tib_vector <- function(
  .key,
  .ptype,
  ...,
  .required = TRUE,
  .fill = NULL,
  .ptype_inner = .ptype,
  .transform = NULL,
  .elt_transform = NULL,
  .input_form = c("vector", "scalar_list", "object"),
  .values_to = NULL,
  .names_to = NULL,
  key = deprecated(),
  ptype = deprecated(),
  required = deprecated(),
  fill = deprecated(),
  ptype_inner = deprecated(),
  transform = deprecated(),
  elt_transform = deprecated(),
  input_form = deprecated(),
  values_to = deprecated(),
  names_to = deprecated()
) {
  rlang::check_dots_empty()
  .key <- .deprecate_arg(.key, key)
  .ptype <- .deprecate_arg(.ptype, ptype)
  .required <- .deprecate_arg(.required, required)
  .fill <- .deprecate_arg(.fill, fill)
  .ptype_inner <- .deprecate_arg(.ptype_inner, ptype_inner)
  .transform_name <- .arg_fn_name({{ .transform }}, {{ transform }})
  .transform <- .deprecate_arg(.transform, transform)
  .elt_transform_name <- .arg_fn_name({{ .elt_transform }}, {{ elt_transform }})
  .elt_transform <- .deprecate_arg(.elt_transform, elt_transform)
  .input_form <- .deprecate_arg(.input_form, input_form)
  .values_to <- .deprecate_arg(.values_to, values_to)
  .names_to <- .deprecate_arg(.names_to, names_to)
  .tib_vector_impl(
    .key = .key,
    .required = .required,
    .ptype = .ptype,
    .fill = .fill,
    .ptype_inner = .ptype_inner,
    .transform = .transform,
    .transform_name = .transform_name,
    .elt_transform = .elt_transform,
    .elt_transform_name = .elt_transform_name,
    .input_form = .input_form,
    .values_to = .values_to,
    .names_to = .names_to
  )
}

#' Implementation of tib_vector
#'
#' @inheritParams .tib_collector
#' @inheritParams .shared-params-tib
#' @inheritParams .shared-params
#' @returns (`tib_vector`) A tibblify vector collector.
#' @keywords internal
.tib_vector_impl <- function(
  .key,
  .ptype,
  ...,
  .required = TRUE,
  .fill = NULL,
  .ptype_inner = .ptype,
  .transform = NULL,
  .elt_transform = NULL,
  .transform_name = NULL,
  .elt_transform_name = NULL,
  .input_form = c("vector", "scalar_list", "object"),
  .values_to = NULL,
  .names_to = NULL,
  .class = NULL,
  .call = caller_env()
) {
  .input_form <- arg_match0(
    .input_form,
    c("vector", "scalar_list", "object"),
    error_call = .call
  )
  .ptype <- vctrs::vec_ptype(.ptype, call = .call, x_arg = ".ptype")
  .ptype_inner <- vctrs::vec_ptype(
    .ptype_inner,
    call = .call,
    x_arg = ".ptype_inner"
  )
  if (!is.null(.fill)) {
    .fill <- .cast_fill(.fill, .ptype, ptype_arg = ".ptype", call = .call)
  }
  .values_to <- .stabilize_values_to(.values_to, .call)
  .names_to <- .stabilize_names_to(.names_to, .values_to, .input_form, .call)

  .tib_collector(
    .key = .key,
    .type = "vector",
    .required = .required,
    .ptype = .ptype,
    .fill = .fill,
    .ptype_inner = .ptype_inner,
    .transform = .transform,
    .transform_name = .transform_name,
    .elt_transform = .elt_transform,
    .elt_transform_name = .elt_transform_name,
    .input_form = .input_form,
    .values_to = .values_to,
    .names_to = .names_to,
    ...,
    .class = .class,
    .call = .call
  )
}

#' Stabilize values_to argument
#'
#' @inheritParams .shared-params
#' @returns (`character(1)` or `NULL`) Validated `.values_to`.
#' @keywords internal
.stabilize_values_to <- function(.values_to, .call) {
  stbl::stabilize_chr_scalar(
    .values_to,
    allow_null = TRUE,
    allow_na = FALSE,
    call = .call
  )
}

#' Stabilize names_to argument
#'
#' @inheritParams .shared-params-tib
#' @inheritParams .shared-params
#' @returns (`character(1)` or `NULL`) Validated `.names_to`.
#' @keywords internal
.stabilize_names_to <- function(.names_to, .values_to, .input_form, .call) {
  if (!is.null(.names_to)) {
    if (is.null(.values_to)) {
      .tibblify_abort(
        "{.arg .names_to} can only be used if {.arg .values_to} is not {.code NULL}.",
        c("tib", "names_to_without_values_to"),
        call = .call
      )
    }
    if (.input_form == "scalar_list") {
      .tibblify_abort(
        '{.arg .names_to} can\'t be used for {.code .input_form = "scalar_list"}.',
        c("tib", "names_to_scalar_list"),
        call = .call
      )
    }
    .names_to <- stbl::stabilize_chr_scalar(
      .names_to,
      allow_na = FALSE,
      call = .call
    )
    if (.names_to == .values_to) {
      .tibblify_abort(
        "{.arg .names_to} must be different from {.arg .values_to}.",
        c("tib", "names_to_equals_values_to"),
        call = .call
      )
    }
  }
  .names_to
}

#' Check if object is a tib vector
#'
#' @inheritParams .shared-params
#' @returns (`logical(1)`) `TRUE` if `x` is a `tib_vector`.
#' @keywords internal
.is_tib_vector <- function(x) {
  inherits(x, "tib_vector")
}

# tib_unspecified --------------------------------------------------------------

#' @rdname tib_spec
#' @export
tib_unspecified <- function(
  .key,
  ...,
  .required = TRUE,
  key = deprecated(),
  required = deprecated()
) {
  rlang::check_dots_empty()
  .key <- .deprecate_arg(.key, key)
  .required <- .deprecate_arg(.required, required)
  .tib_collector(
    .key = .key,
    .type = "unspecified",
    .required = .required,
    .class = "tib_unspecified"
  )
}

#' Check if object is a tib unspecified
#'
#' @inheritParams .shared-params
#' @returns (`logical(1)`) `TRUE` if `x` is a `tib_unspecified`.
#' @keywords internal
.is_tib_unspecified <- function(x) {
  inherits(x, "tib_unspecified")
}

# deprecation helper -----------------------------------------------------------

#' Handle deprecated arguments
#'
#' @param good_arg (`any`) The value of the new argument.
#' @param bad_arg (`any`) The value of the deprecated argument.
#' @param fn_name (`character(1)`) Name of the calling function.
#' @param pkg_version (`character(1)`) Package version when deprecation
#'   occurred.
#' @param good_arg_name (`character(1)`) Name of the new argument.
#' @param bad_arg_name (`character(1)`) Name of the deprecated argument.
#' @param user_env (`environment`) The environment from which the calling
#'   function is being called.
#' @inheritParams .shared-params
#' @returns (`any`) The value to use.
#' @keywords internal
.deprecate_arg <- function(
  good_arg,
  bad_arg,
  fn_name = rlang::call_name(rlang::caller_call()),
  pkg_version = "0.4.0",
  good_arg_name = rlang::caller_arg(good_arg),
  bad_arg_name = rlang::caller_arg(bad_arg),
  .call = rlang::caller_env(),
  user_env = rlang::caller_env(2)
) {
  force(fn_name)
  if (lifecycle::is_present(bad_arg)) {
    lifecycle::deprecate_soft(
      pkg_version,
      glue::glue("{fn_name}({bad_arg_name} = )"),
      glue::glue("{fn_name}({good_arg_name} = )"),
      env = .call,
      user_env = user_env
    )
    return(bad_arg)
  }
  return(good_arg)
}
