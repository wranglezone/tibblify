# errors in .transform are classed and report the path (#152)

    Code
      tibblify(x, spec)
    Condition <tibblify-error-parse-transform>
      Error in `tibblify()`:
      ! Problem while applying `.transform` to `x`
      Caused by error in `stop()`:
      ! 12

---

    Code
      tibblify(x, spec)
    Condition <tibblify-error-parse-transform>
      Error in `tibblify()`:
      ! Problem while applying `.transform` to `x`
      Caused by error in `.transform()`:
      ! boom

# errors in .elt_transform are classed (#152)

    Code
      tibblify(x, spec)
    Condition <tibblify-error-parse-transform>
      Error in `tibblify()`:
      ! Problem while applying `.elt_transform` to `x[[1]]$x`
      Caused by error in `.elt_transform()`:
      ! boom

---

    Code
      tibblify(x, spec)
    Condition <tibblify-error-parse-transform>
      Error in `tibblify()`:
      ! Problem while applying `.elt_transform` to `x[[1]]$x`
      Caused by error in `stop()`:
      ! a

