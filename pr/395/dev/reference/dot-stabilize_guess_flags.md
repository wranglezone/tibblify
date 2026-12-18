# Stabilize the flag arguments shared by the `guess_tspec_*()` functions

Stabilize the flag arguments shared by the `guess_tspec_*()` functions

## Usage

``` r
.stabilize_guess_flags(
  empty_list_unspecified,
  simplify_list,
  inform_unspecified,
  call
)
```

## Arguments

- empty_list_unspecified:

  (`logical(1)`) Treat empty lists as unspecified?

- simplify_list:

  (`logical(1)`) Should scalar lists be simplified to vectors?

- inform_unspecified:

  (`logical(1)`) Inform about fields whose type could not be determined?

- call:

  (`environment`) The environment to use for error messages.

## Value

(`list`) A list with the stabilized logical scalars
`empty_list_unspecified`, `simplify_list`, and `inform_unspecified`.
