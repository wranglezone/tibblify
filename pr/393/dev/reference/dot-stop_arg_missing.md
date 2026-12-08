# Error for a missing argument

Error for a missing argument

## Usage

``` r
.stop_arg_missing(arg, call = caller_env())
```

## Arguments

- arg:

  (`character(1)`) An argument name. This name will be mentioned in
  error messages as the input that is at the origin of a problem.

- call:

  (`environment`) The environment to use for error messages.

## Value

Does not return; throws an error.
