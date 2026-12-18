# Changelog

## tibblify (development version)

- [`tib_chr_date()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  and
  [`tib_chr_date_vec()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  now parse dates with
  [`stbl::to_date()`](https://stbl.wrangle.zone/reference/to_date.html),
  and the default `.format` accepts `"%Y-%m-%d"`, `"%Y/%m/%d"`,
  `"%Y-%m-%d %H:%M:%S"`, and `"%Y/%m/%d %H:%M:%S"`. `.format` can now be
  a character vector, and strings that cannot be parsed with any
  accepted format now error instead of silently becoming `NA`
  ([\#394](https://github.com/wranglezone/tibblify/issues/394)).
- [`tib_chr_date_vec()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  now properly applies `.format` to each element *before* casting, so
  formats other than `"%Y-%m-%d"` now work for vector fields
  ([\#394](https://github.com/wranglezone/tibblify/issues/394)).
- All errors thrown from R and C code now have classes, such as
  `tibblify-error-tspec-missing_field`, which all inherit from
  `tibblify-error`
  ([\#262](https://github.com/wranglezone/tibblify/issues/262),
  [\#388](https://github.com/wranglezone/tibblify/issues/388)). Errors
  thrown by `.transform` and `.elt_transform` functions are now classed
  (`tibblify-error-parse-transform`) and report the path to the failing
  field ([\#152](https://github.com/wranglezone/tibblify/issues/152)).
- [`tibblify()`](https://tibblify.wrangle.zone/dev/reference/tibblify.md)
  now always processes data frames (including nested ones, such as those
  created by
  [`jsonlite::fromJSON()`](https://rdrr.io/pkg/jsonlite/man/fromJSON.html))
  as column-major, regardless of `.input_form`, and always respects
  `.required` and `.fill` for fields that are missing from the input.
  Previously, data frames in a row-major spec ignored `.required` and
  `.fill`, and `.input_form = "colmajor"` required every field even if
  some were marked as optional
  ([\#182](https://github.com/wranglezone/tibblify/issues/182),
  [\#383](https://github.com/wranglezone/tibblify/issues/383)).
- [`tspec_df()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md),
  [`tspec_row()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md),
  [`tspec_object()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md),
  [`tspec_recursive()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md),
  [`tspec_combine()`](https://tibblify.wrangle.zone/dev/reference/tspec_combine.md),
  [`tib_row()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md),
  [`tib_df()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md),
  and
  [`tib_recursive()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  now error when more than one field uses the same `.key`, and gain a
  `.duplicate_keys` argument to warn instead or skip the check
  ([\#139](https://github.com/wranglezone/tibblify/issues/139)).
- `tspec_*()` now always accept empty lists
  ([`list()`](https://rdrr.io/r/base/list.html)) for vector fields, so
  the `.vector_allows_empty_list` argument is deprecated and no longer
  needed. Required fields treat
  [`list()`](https://rdrr.io/r/base/list.html) as an empty vector, and
  optional fields use `.fill`
  ([\#363](https://github.com/wranglezone/tibblify/issues/363)).
- `tib_*()` functions now use `.fill` when a field is `NULL` or
  otherwise has length 0 (e.g.,
  [`list()`](https://rdrr.io/r/base/list.html) or
  [`character()`](https://rdrr.io/r/base/character.html)), treating it
  the same as an absent field
  ([\#231](https://github.com/wranglezone/tibblify/issues/231)).
- `.fill` arguments now accept values that can be losslessly coerced to
  the expected type, such as `"1"` when an integer or double is expected
  ([\#337](https://github.com/wranglezone/tibblify/issues/337),
  [\#340](https://github.com/wranglezone/tibblify/issues/340)).
- [`tibblify()`](https://tibblify.wrangle.zone/dev/reference/tibblify.md)
  now accepts values that can be losslessly coerced to the expected
  type, such as `"1"` when an integer or double is expected, and “false
  lists” that trivially [`unlist()`](https://rdrr.io/r/base/unlist.html)
  to the expected type (such as `list(list("a"))`)
  ([\#330](https://github.com/wranglezone/tibblify/issues/330)).

## tibblify 0.4.2

CRAN release: 2026-09-11

- Length-0 vectors are now treated as `NULL` and ignored by
  [`tibblify()`](https://tibblify.wrangle.zone/dev/reference/tibblify.md)
  for optional fields
  ([\#332](https://github.com/wranglezone/tibblify/issues/332),
  [\#334](https://github.com/wranglezone/tibblify/issues/334)).

## tibblify 0.4.1

CRAN release: 2026-05-12

- Fixed type mismatch in C code
  ([\#323](https://github.com/wranglezone/tibblify/issues/323)).

## tibblify 0.4.0

CRAN release: 2026-05-09

### Breaking changes

- All arguments of functions that accept meaningful named `...` are now
  prefixed with `.` to minimize conflicts with column and object names
  in `...`. The un-dotted versions of the arguments are still accepted,
  but calling functions directly with un-dotted arguments will produce a
  warning once per session (see `?lifecycle::deprecate_soft()`).
  Un-dotted arguments will be phased out in a future version of this
  package, so we recommend switching to the dot-prefixed versions. See
  [`?tspec_df`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md)
  and `?tib_scalar()` for details
  ([\#228](https://github.com/wranglezone/tibblify/issues/228)).

### Potential breaking changes

- All code has been refactored for maintainability. While we were
  careful to ensure that output is unchanged, it is possible that a
  corner case is no longer handled how it was in version 0.3.0. Please
  notify us (<https://github.com/wranglezone/tibblify/issues>) if
  something has changed for the worse in an unexpected way
  ([\#243](https://github.com/wranglezone/tibblify/issues/243)).

### New features

- The
  [`guess_tspec()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md)
  variants
  [`guess_tspec_list()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md)
  and
  [`guess_tspec_object_list()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md)
  are now exported (along with
  [`guess_tspec_df()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md)
  and
  [`guess_tspec_object()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md),
  which were already exported).
  [`guess_tspec()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md)
  should correctly guess the format in most cases, but you can call the
  variant directly if you think
  [`guess_tspec()`](https://tibblify.wrangle.zone/dev/reference/guess_tspec.md)
  is dispatching incorrectly
  ([\#249](https://github.com/wranglezone/tibblify/issues/249)).
- [`untibblify()`](https://tibblify.wrangle.zone/dev/reference/untibblify.md)
  now automatically uses the `tib_spec` attribute when present, so
  tibblified objects can be round-tripped without explicitly passing the
  spec ([\#235](https://github.com/wranglezone/tibblify/issues/235)).
- [`parse_openapi_spec()`](https://tibblify.wrangle.zone/dev/reference/parse_openapi_spec.md)
  supports many more fields and works for many more APIs
  ([\#170](https://github.com/wranglezone/tibblify/issues/170),
  [\#186](https://github.com/wranglezone/tibblify/issues/186),
  [\#190](https://github.com/wranglezone/tibblify/issues/190),
  [\#200](https://github.com/wranglezone/tibblify/issues/200),
  [@jonthegeek](https://github.com/jonthegeek) and
  [@mgirlich](https://github.com/mgirlich)).

### Bug fixes

- The underlying C implementation has been updated to comply with R’s C
  API. We also fixed various bugs during this update
  ([\#203](https://github.com/wranglezone/tibblify/issues/203),
  [\#204](https://github.com/wranglezone/tibblify/issues/204),
  [\#222](https://github.com/wranglezone/tibblify/issues/222)).

### Documentation

- All vignettes and the documentation of all functions have been updated
  for clarity
  ([\#243](https://github.com/wranglezone/tibblify/issues/243)).

## tibblify 0.3.1

CRAN release: 2024-01-11

- New
  [`parse_openapi_spec()`](https://tibblify.wrangle.zone/dev/reference/parse_openapi_spec.md)
  and
  [`parse_openapi_schema()`](https://tibblify.wrangle.zone/dev/reference/parse_openapi_spec.md)
  to convert an OpenAPI specification to a tibblify specification.

- Fix ptype of a
  [`tib_vector()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  inside a
  [`tib_df()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md).

- New
  [`unpack_tspec()`](https://tibblify.wrangle.zone/dev/reference/unpack_tspec.md)
  to unpack the elements of
  [`tib_row()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  fields ([\#165](https://github.com/wranglezone/tibblify/issues/165)).

- Improved printing of lists parsed with
  [`tspec_object()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md).

- Improved performance of the `tspec()` family.

- Improved guessing.

## tibblify 0.3.0

CRAN release: 2022-11-16

- In column major format all fields are required.

- Fixed a memory leak.

- [`tib_vector()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  is now uses less memory and is faster.

- `tspec_*()`,
  [`tib_df()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md),
  and
  [`tib_row()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  now discard `NULL` in `...`. This makes it easier to add a field
  conditionally with, for example `tspec_df(if (x) tib_int("a"))`.

- [`tib_variant()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  and
  [`tib_vector()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  give you more control for transforming:

  - `transform` is now applied to the whole vector.

  - There is a new `elt_transform` argument that is applied to every
    element.

- New
  [`tspec_recursive()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md)
  and
  [`tib_recursive()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
  to parse tree like structure, e.g. a directory structure with its
  children.

## tibblify 0.2.0

CRAN release: 2022-07-14

Major rewrite of the tibblify package with lots of benefits:

- [`tibblify()`](https://tibblify.wrangle.zone/dev/reference/tibblify.md)
  is now implemented in C and therefore way faster.

- Support of column major format.

- Support for vectors as scalar lists and objects.

- Specification functions have been renamed

  - `lcols()` to
    [`tspec_df()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md)
  - new specs
    [`tspec_object()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md)
    and
    [`tspec_row()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md)
  - `lcol_int()` to
    [`tib_int()`](https://tibblify.wrangle.zone/dev/reference/tib_spec.md)
    etc

- [`tspec_df()`](https://tibblify.wrangle.zone/dev/reference/tspec_df.md)
  gains an argument `.names_to` to store the names of a recordlist in a
  column.

- Added
  [`untibblify()`](https://tibblify.wrangle.zone/dev/reference/untibblify.md)
  to turn a tibble into a nested list, i.e. to reverse the action of
  [`tibblify()`](https://tibblify.wrangle.zone/dev/reference/tibblify.md).

- Added `spec_combine()` to combine multiple specifications.

- Added argument `unspecified` to
  [`tibblify()`](https://tibblify.wrangle.zone/dev/reference/tibblify.md)
  to control how to handle unspecified fields.

- Many bugfixes.

## tibblify 0.1.0

CRAN release: 2020-09-23

- First CRAN release.
