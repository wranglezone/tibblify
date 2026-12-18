# Signal an internal error

Internal errors indicate a bug in tibblify rather than a problem with
user input.

## Usage

``` r
.stop_internal(message, subclass, call = caller_env(), message_env = call, ...)
```

## Arguments

- message:

  (`character`) A cli message template.

- subclass:

  (`character`) Class(es) to assign to the error, in addition to
  "internal".

- call:

  (`environment`) The environment to use for error messages.

- message_env:

  (`environment`) The environment used to evaluate glue fields in
  `message`.

- ...:

  Additional parameters passed to
  [`cli::cli_abort()`](https://cli.r-lib.org/reference/cli_abort.html)
  and on to
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html).

## Value

Does not return; throws an error.
