#' Elevate a field to a tspec
#'
#' Extract a nested field from a `tspec` and convert it to a top-level
#' `tspec_*()` object. `field_to_tspec()` dispatches to the appropriate
#' variant based on the type of the field. Use `field_to_tspec_df()`,
#' `field_to_tspec_row()`, or `field_to_tspec_recursive()` to extract a field
#' to the specified tspec type.
#'
#' @param spec (`tspec`) A tibblify specification.
#' @inheritParams .shared-params
#'
#' @returns A tibblify specification ([tspec_df()], [tspec_row()], or
#'   [tspec_recursive()]).
#' @export
#'
#' @examples
#' spec <- tspec_df(
#'   tib_int("id"),
#'   tib_df(
#'     "address",
#'     tib_chr("street"),
#'     tib_chr("city")
#'   )
#' )
#'
#' field_to_tspec(spec, "address")
#' field_to_tspec_row(spec, "address")
field_to_tspec <- function(spec, name) {
  field <- .get_nested_field(spec, name)
  switch(
    field[["type"]],
    df = field_to_tspec_df(spec, name),
    row = field_to_tspec_row(spec, name),
    recursive = field_to_tspec_recursive(spec, name)
  )
}

#' @rdname field_to_tspec
#' @export
field_to_tspec_df <- function(spec, name) {
  field <- .get_nested_field(spec, name)
  tspec_df(
    !!!field[["fields"]],
    .names_to = field[["names_col"]],
    .duplicate_keys = "allow"
  )
}

#' @rdname field_to_tspec
#' @export
field_to_tspec_row <- function(spec, name) {
  field <- .get_nested_field(spec, name)
  tspec_row(
    !!!field[["fields"]],
    .duplicate_keys = "allow"
  )
}

#' @rdname field_to_tspec
#' @export
field_to_tspec_recursive <- function(spec, name) {
  field <- .get_field_of_type(spec, name, "recursive", "tib_recursive")
  tspec_recursive(
    !!!field[["fields"]],
    .children = field[["child"]],
    .children_to = field[["children_to"]],
    .duplicate_keys = "allow"
  )
}

# helpers ----------------------------------------------------------------------

#' Extract a nested (df, row, or recursive) field from a spec
#'
#' @inheritParams .shared-params
#' @returns (`tib_collector`) The field spec.
#' @keywords internal
.get_nested_field <- function(spec, name, .call = caller_env()) {
  field <- .get_field(spec, name, .call)
  .check_nested_field(field, name, .call)
  field
}

#' Extract a field of a specific type from a spec
#'
#' @param type (`character(1)`) The expected field type string.
#' @param fn_name (`character(1)`) The name of the tib constructor function
#'   for use in error messages.
#' @inheritParams .shared-params
#' @returns (`tib_collector`) The field spec.
#' @keywords internal
.get_field_of_type <- function(
  spec,
  name,
  type,
  fn_name,
  .call = caller_env()
) {
  field <- .get_field(spec, name, .call)
  if (field[["type"]] != type) {
    .stop_field_wrong_type(
      name,
      field[["type"]],
      paste0("{.fn ", fn_name, "}"),
      .call = .call
    )
  }
  field
}

#' Get a named field from a spec
#'
#' @inheritParams .shared-params
#' @returns (`tib_collector`) The field spec. Throws an error if `spec` isn't a
#'   tspec, `name` isn't a string, or the field doesn't exist.
#' @keywords internal
.get_field <- function(spec, name, .call = caller_env()) {
  .check_tspec(spec, call = .call)
  # `allowed_values = NULL` means "anything goes", so use `NA` (which is
  # rejected by `allow_na = FALSE` anyway) when the spec has no fields.
  known_fields <- names(spec[["fields"]]) %||% NA_character_
  name <- stbl::stabilize_chr_scalar(
    name,
    allow_na = FALSE,
    allowed_values = known_fields,
    call = .call
  ) |>
    stbl::replace_stbl_error(
      message = "Field {.field {name}} doesn't exist in {.arg spec}.",
      stbl_error_subclass = "allowed_values",
      new_error_class = stbl::compile_pkg_error_classes(
        "tibblify",
        "tspec",
        "missing_field"
      ),
      message_env = current_env()
    )
  spec[["fields"]][[name]]
}

#' Check that a field is a df, row, or recursive field
#'
#' @param field (`tib_collector`) The field to check.
#' @inheritParams .shared-params
#' @returns `field` (invisibly) if valid; otherwise throws an error.
#' @keywords internal
.check_nested_field <- function(field, name, .call = caller_env()) {
  if (!field[["type"]] %in% c("df", "row", "recursive")) {
    .stop_field_wrong_type(
      name,
      field[["type"]],
      "{.fn tib_df}, {.fn tib_row}, or {.fn tib_recursive}",
      .call = .call
    )
  }
  invisible(field)
}

#' Error for a field of the wrong type
#'
#' @param type_act (`character(1)`) The actual type of the field.
#' @param expected (`character(1)`) A cli-formatted description of the
#'   expected field type(s).
#' @inheritParams .shared-params
#' @inherit .tibblify_abort return
#' @keywords internal
.stop_field_wrong_type <- function(
  name,
  type_act,
  expected,
  .call = caller_env()
) {
  .tibblify_abort(
    c(
      paste0("Field {.field {name}} must be a ", expected, " field."),
      x = "Field {.field {name}} is a {.fn tib_{type_act}} field."
    ),
    c("tspec", "wrong_field_type"),
    call = .call,
    message_env = current_env()
  )
}
