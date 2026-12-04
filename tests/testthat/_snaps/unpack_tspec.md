# names are repaired (#165)

    Code
      (expect_error(unpack_tspec(spec, names_repair = "minimal")))
    Output
      <error/rlang_error>
      Error in `unpack_tspec()`:
      ! `names_repair` must be one of "unique", "universal", "check_unique", "unique_quiet", or "universal_quiet", not "minimal".

