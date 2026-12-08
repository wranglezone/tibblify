# Create a tib collector

Create a tib collector

## Usage

``` r
.tib_collector(
  .key,
  .type,
  ...,
  .required = TRUE,
  .class = NULL,
  .transform = NULL,
  .elt_transform = NULL,
  .transform_name = NULL,
  .elt_transform_name = NULL,
  .call = caller_env()
)
```

## Arguments

- .key:

  (`character`) The path of names to the field in the object.

- .type:

  (`character(1)`) The type of the collector.

- .required:

  (`logical(1)`) Throw an error if the field does not exist?

- .class:

  (`character` or `NULL`) Additional classes for the collector.

- .transform:

  (`function` or `NULL`) A function to apply to the whole vector after
  casting to `.ptype_inner`.

- .elt_transform:

  (`function` or `NULL`) A function to apply to each element before
  casting to `.ptype_inner`.

- .transform_name:

  (`character(1)` or `NULL`) The name of `transform` recorded in the
  spec. Specs created before names were recorded lack it, as do
  anonymous functions.

- .elt_transform_name:

  (`character(1)` or `NULL`) The name of `.elt_transform` recorded in
  the spec. Specs created before names were recorded lack it, as do
  anonymous functions.

- .call:

  (`environment`) The environment to use for error messages.

## Value

(`tib_collector`) A tibblify collector.
