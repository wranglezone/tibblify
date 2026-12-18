# Create a tibblify specification

Use `tspec_df()` to specify how to convert a list of objects to a
tibble. Use `tspec_row()` to specify how to convert an object to a
one-row tibble. Use `tspec_object()` to specify how to convert an object
to a list.

## Usage

``` r
tspec_df(
  ...,
  .input_form = c("rowmajor", "colmajor"),
  .names_to = NULL,
  .duplicate_keys = c("error", "warn", "allow"),
  .vector_allows_empty_list = deprecated(),
  vector_allows_empty_list = deprecated()
)

tspec_object(
  ...,
  .input_form = c("rowmajor", "colmajor"),
  .duplicate_keys = c("error", "warn", "allow"),
  .vector_allows_empty_list = deprecated(),
  vector_allows_empty_list = deprecated()
)

tspec_row(
  ...,
  .input_form = c("rowmajor", "colmajor"),
  .duplicate_keys = c("error", "warn", "allow"),
  .vector_allows_empty_list = deprecated(),
  vector_allows_empty_list = deprecated()
)

tspec_recursive(
  ...,
  .children,
  .children_to = .children,
  .input_form = c("rowmajor", "colmajor"),
  .duplicate_keys = c("error", "warn", "allow"),
  .vector_allows_empty_list = deprecated(),
  vector_allows_empty_list = deprecated()
)
```

## Arguments

- ...:

  (`tib_collector` or `tspec`) Column specifications created by
  `tib_*()` or `tspec_*()`. If the dots are named, the name will be used
  for the resulting column. Otherwise, the name of the input will be
  used for the column name.

- .input_form:

  (`character(1)`) How to interpret a list that is not a data frame
  (data frames are always treated as column-major, regardless of
  `.input_form`). Can be one of:

  - `"rowmajor"`: The default. List inputs are treated as a list of rows
    (objects).

  - `"colmajor"`: List inputs are treated as a named list of columns.

- .names_to:

  (`character(1)` or `NULL`) The name of the column in the output which
  will contain the names of top-level elements of the input named list.
  If `NULL`, the default, no name column is created.

- .duplicate_keys:

  (`character(1)`) What to do if more than one field uses the same
  `.key`. Can be one of:

  - `"error"`: The default. Throw an error.

  - `"warn"`: Allow the duplicates, but warn.

  - `"allow"`: Allow the duplicates without checking.

  Keys are compared as a whole, so `c("a", "b")` and `c("a", "c")` are
  different keys.

- .vector_allows_empty_list, vector_allows_empty_list:

  **\[deprecated\]** Deprecated as of tibblify 0.5.0. Empty lists are
  now always accepted for vector fields. A required field treats
  [`list()`](https://rdrr.io/r/base/list.html) as an empty vector, and
  an optional field uses `.fill`.

- .children:

  (`character(1)`) The name of the field that contains the children.

- .children_to:

  (`character(1)`) The column name in which to store the children.

## Value

A tibblify specification.

## Examples

``` r
tspec_df(
  id = tib_int("id"),
  name = tib_chr("name"),
  aliases = tib_chr_vec("aliases")
)
#> tspec_df(
#>   tib_int("id"),
#>   tib_chr("name"),
#>   tib_chr_vec("aliases"),
#> )

# Equivalent to
tspec_df(
  tib_int("id"),
  tib_chr("name"),
  tib_chr_vec("aliases")
)
#> tspec_df(
#>   tib_int("id"),
#>   tib_chr("name"),
#>   tib_chr_vec("aliases"),
#> )

# To create multiple columns of the same type use the bang-bang-bang (`!!!`)
# operator together with `purrr::map()`
tspec_df(
  !!!purrr::map(rlang::set_names(c("id", "age")), tib_int),
  !!!purrr::map(rlang::set_names(c("name", "title")), tib_chr)
)
#> tspec_df(
#>   tib_int("id"),
#>   tib_int("age"),
#>   tib_chr("name"),
#>   tib_chr("title"),
#> )

# The `tspec_*()` functions can also be nested
spec1 <- tspec_object(
  int = tib_int("int"),
  chr = tib_chr("chr")
)
spec2 <- tspec_object(
  int2 = tib_int("int2"),
  chr2 = tib_chr("chr2")
)

tspec_df(spec1, spec2)
#> tspec_df(
#>   tib_int("int"),
#>   tib_chr("chr"),
#>   tib_int("int2"),
#>   tib_chr("chr2"),
#> )
```
