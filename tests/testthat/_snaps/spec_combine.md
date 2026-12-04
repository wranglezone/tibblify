# nice error when combining non-specs (#65)

    Code
      tspec_combine(df_spec, tib_int("a"))
    Condition <tibblify-error-combine-non_tspec_element>
      Error in `tspec_combine()`:
      ! Every element of `...` must be a tibblify spec.
      x Element 2 has class <tib_scalar_integer>.

# nice error for unknown spec type (#65)

    Code
      tspec_combine(df_spec, df_spec)
    Condition <tibblify-error-internal-unknown_spec_type>
      Error in `tspec_combine()`:
      ! Unknown spec type
      i This is an internal error that was detected in the tibblify package.
        Please report it at <https://github.com/wranglezone/tibblify/issues> with a reprex (<https://tidyverse.org/help/>) and the full backtrace.

# nice error for unknown tib type (#65)

    Code
      .signal_parent(tspec_combine(df_spec, df_spec))
    Condition <tibblify-error-internal-unknown_tib_type>
      Error in `tspec_combine()`:
      ! Unknown tib type
      i This is an internal error that was detected in the tibblify package.
        Please report it at <https://github.com/wranglezone/tibblify/issues> with a reprex (<https://tidyverse.org/help/>) and the full backtrace.

# tspec_combine() errors if combined fields share a key (#139)

    Code
      tspec_combine(spec1, spec2)
    Condition <tibblify-error-spec-duplicate_keys>
      Error in `tspec_combine()`:
      ! Each field must use a unique `.key`.
      x Key `x` is used by fields a and b.
      i Use `.duplicate_keys = "allow"` to process the same key in multiple fields.

