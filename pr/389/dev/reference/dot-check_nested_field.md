# Check that a field is a df, row, or recursive field

Check that a field is a df, row, or recursive field

## Usage

``` r
.check_nested_field(field, name, .call = caller_env())
```

## Arguments

- field:

  (`tib_collector`) The field to check.

- name:

  (`character(1)`) The name of the field.

- .call:

  (`environment`) The environment to use for error messages.

## Value

`field` (invisibly) if valid; otherwise throws an error.
