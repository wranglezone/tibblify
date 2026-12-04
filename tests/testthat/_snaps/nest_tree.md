# nest_tree checks arguments (#163)

    Code
      (expect_error(nest_tree(df, "not-there"), class = "vctrs_error_subscript_oob"))
    Output
      <error/vctrs_error_subscript_oob>
      Error in `nest_tree()`:
      ! Can't select columns that don't exist.
      x Column `not-there` doesn't exist.
    Code
      (expect_error(nest_tree(df, id, parent_col = "not-there"), class = "vctrs_error_subscript_oob")
      )
    Output
      <error/vctrs_error_subscript_oob>
      Error in `nest_tree()`:
      ! Can't select columns that don't exist.
      x Column `not-there` doesn't exist.
    Code
      (expect_error(nest_tree(df, id, parent, children_to = 1L), class = "vctrs_error_cast")
      )
    Output
      <error/vctrs_error_cast>
      Error in `nest_tree()`:
      ! Can't convert `children_to` <integer> to <character>.
    Code
      (expect_error(nest_tree(df, id, parent, children_to = c("a", "b")), class = "vctrs_error_assert_size")
      )
    Output
      <error/vctrs_error_assert_size>
      Error in `nest_tree()`:
      ! `children_to` must have size 1, not size 2.

# nest_tree checks column ids and parents have compatible types (#163)

    Code
      (expect_error(nest_tree(df, id, parent, children_to = "children")))
    Output
      <error/vctrs_error_cast>
      Error in `nest_tree()`:
      ! Can't convert `x$parent` <character> to match type of `x$id` <integer>.

