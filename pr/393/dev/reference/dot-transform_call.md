# Build a call that represents a transform function

Build a call that represents a transform function

## Usage

``` r
.transform_call(transform, arg = ".transform", transform_name = NULL)
```

## Arguments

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

A call using the recorded name of `transform`. If the spec has no name,
a name found by searching the function's environment and the global
environment is used. Otherwise `arg()`.
