# Apply a transform function, classing any error

Called from C. Errors from `.transform` are caught and re-thrown with a
class so they can be handled like any other tibblify error.

## Usage

``` r
.apply_transform(value, transform, arg = ".transform", transform_name = NULL)
```

## Arguments

- value:

  The value to transform.

- transform:

  (`function`) The transform function.

- arg:

  (`character(1)`) The name of the argument that supplied `transform`,
  either ".transform" or ".elt_transform".

- transform_name:

  (`character(1)` or `NULL`) The name of `transform` recorded in the
  spec. Specs created before names were recorded lack it, as do
  anonymous functions.

## Value

The transformed value.
