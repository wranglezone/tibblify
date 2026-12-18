# Combine transform names from a list of tibs

Combine transform names from a list of tibs

## Usage

``` r
.tib_combine_transform_name(tib_list, transform)
```

## Arguments

- tib_list:

  (`list`) A list of tib fields.

- transform:

  (`function` or `NULL`) The combined transform function.

## Value

(`character(1)` or `NULL`) The name of the first tib's transform, or
`NULL` if there is no transform or no name.
