# guess_tspec_list errors informatively for empty input

    Code
      guess_tspec_list(list())
    Condition <tibblify-error-guess-empty_input>
      Error in `guess_tspec_list()`:
      ! `list()` must not be empty.

# guess_tspec_list errors informatively for bad objects

    Code
      guess_tspec_list(list(a = 1, 1))
    Condition <tibblify-error-shape-untibblifiable_object>
      Error in `guess_tspec_list()`:
      ! `list(a = 1, 1)` is neither an object nor a list of objects.
      An object
      v is a list,
      x is fully named,
      v and has unique names.
      A list of objects is
      x a data frame or
      v a list and
      x each element is `NULL` or an object.

---

    Code
      guess_tspec_list(list(a = 1, a = 1))
    Condition <tibblify-error-shape-untibblifiable_object>
      Error in `guess_tspec_list()`:
      ! `list(a = 1, a = 1)` is neither an object nor a list of objects.
      An object
      v is a list,
      v is fully named,
      x and has unique names.
      A list of objects is
      x a data frame or
      v a list and
      x each element is `NULL` or an object.

