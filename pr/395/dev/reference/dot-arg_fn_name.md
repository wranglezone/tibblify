# Get the name of a function argument

Resolves the name of the function supplied to a (possibly deprecated)
argument, so it can be stored in the spec and used in error messages.

## Usage

``` r
.arg_fn_name(good, bad)
```

## Arguments

- good:

  (`function`, `formula`, or `NULL`) The current argument. Pass it with
  `{{ }}` so its expression is preserved.

- bad:

  (`function`, `formula`, `NULL`, or `deprecated()`) The deprecated
  argument. Pass it with `{{ }}`.

## Value

(`character(1)` or `NULL`) The function's name, if there is one.
