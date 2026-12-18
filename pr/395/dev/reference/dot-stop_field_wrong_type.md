# Error for a field of the wrong type

Error for a field of the wrong type

## Usage

``` r
.stop_field_wrong_type(name, type_act, expected, .call = caller_env())
```

## Arguments

- name:

  (`character(1)`) The name of the field.

- type_act:

  (`character(1)`) The actual type of the field.

- expected:

  (`character(1)`) A cli-formatted description of the expected field
  type(s).

- .call:

  (`environment`) The environment to use for error messages.

## Value

Does not return; throws an error.
