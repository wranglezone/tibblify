# Validate that an input is a tibblify spec

Validate that an input is a tibblify spec

## Usage

``` r
.check_tspec(spec, arg = caller_arg(spec), call = caller_env())
```

## Arguments

- spec:

  (`tspec` or `NULL`) A spec object describing the structure of `x`.

- arg:

  (`character(1)`) An argument name. This name will be mentioned in
  error messages as the input that is at the origin of a problem.

- call:

  (`environment`) The environment to use for error messages.

## Value

`spec` (invisibly) if valid; otherwise throws an error.
