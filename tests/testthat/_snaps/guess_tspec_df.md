# guess_tspec_df gives nice errors

    Code
      guess_tspec_df(list(a = 1))
    Condition <tibblify-error-shape-not_object_list>
      Error in `guess_tspec_df()`:
      ! `list(a = 1)` must be a list of objects.

---

    Code
      guess_tspec_df(1:3)
    Condition
      Error in `guess_tspec_df()`:
      ! `1:3` must be a list, not an integer vector.

# inform about unspecified elements

    Code
      guess_tspec_df(tibble(lgl = NA), inform_unspecified = TRUE)
    Message
      The spec contains 1 unspecified field:
      * lgl
    Output
      tspec_df(
        tib_unspecified("lgl"),
      )

