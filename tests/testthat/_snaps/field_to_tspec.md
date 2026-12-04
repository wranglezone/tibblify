# field_to_tspec missing field message is stable (#262)

    Code
      field_to_tspec(tspec_df(tib_int("id")), "missing")
    Condition <tibblify-error-tspec-missing_field>
      Error in `field_to_tspec()`:
      ! Field missing doesn't exist in `spec`.

