# Get the name of a function from the expression that supplied it

Get the name of a function from the expression that supplied it

## Usage

``` r
.fn_name(f)
```

## Arguments

- f:

  (`function`) A function, passed with `{{ }}`.

## Value

(`character(1)` or `NULL`) The name of `f`, with any `base::` prefix
removed. `NULL` if `f` is not a function or is anonymous.
