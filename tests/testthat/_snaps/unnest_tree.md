# unnest_tree checks arguments (#163)

    Code
      (expect_error(unnest_tree(df, id_col = "not-there")))
    Output
      <error/vctrs_error_subscript_oob>
      Error in `unnest_tree()`:
      ! Can't select columns that don't exist.
      x Column `not-there` doesn't exist.
    Code
      (expect_error(unnest_tree(df, id_col, children = "not-there")))
    Output
      <simpleError in unnest_tree(df, id_col, children = "not-there"): unused argument (children = "not-there")>
    Code
      (expect_error(unnest_tree(df, id_col, children = 1:2)))
    Output
      <simpleError in unnest_tree(df, id_col, children = 1:2): unused argument (children = 1:2)>
    Code
      (expect_error(unnest_tree(df, id, children, level_to = 1L)))
    Output
      <error/vctrs_error_cast>
      Error in `unnest_tree()`:
      ! Can't convert `level_to` <integer> to <character>.
    Code
      (expect_error(unnest_tree(df, id, children, level_to = c("a", "b"))))
    Output
      <error/vctrs_error_assert_size>
      Error in `unnest_tree()`:
      ! `level_to` must have size 1, not size 2.
    Code
      (expect_error(unnest_tree(df, id, children, parent_to = 1L)))
    Output
      <error/vctrs_error_cast>
      Error in `unnest_tree()`:
      ! Can't convert `parent_to` <integer> to <character>.
    Code
      (expect_error(unnest_tree(df, id, children, parent_to = c("a", "b"))))
    Output
      <error/vctrs_error_assert_size>
      Error in `unnest_tree()`:
      ! `parent_to` must have size 1, not size 2.
    Code
      (expect_error(unnest_tree(df, id, children, ancestors_to = 1L)))
    Output
      <error/vctrs_error_cast>
      Error in `unnest_tree()`:
      ! Can't convert `ancestors_to` <integer> to <character>.
    Code
      (expect_error(unnest_tree(df, id, children, ancestors_to = c("a", "b"))))
    Output
      <error/vctrs_error_assert_size>
      Error in `unnest_tree()`:
      ! `ancestors_to` must have size 1, not size 2.

# unnest_tree checks child col type (#163)

    Code
      (expect_error(unnest_tree(df, id, children)))
    Output
      <error/rlang_error>
      Error in `unnest_tree()`:
      ! `children` must be a list, not the number 1.

# unnest_tree can handle children of different types (#163)

    Code
      (expect_error(unnest_tree(df, id, children)))
    Output
      <error/vctrs_error_ptype2>
      Error in `unnest_tree()`:
      ! Can't combine `out_ptype$id` <integer> and `x$id` <character>.

