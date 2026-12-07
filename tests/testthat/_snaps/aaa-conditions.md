# .tibblify_abort() signals a classed error (#388)

    Code
      .tibblify_abort("Something went wrong with {.arg x}.", "test_class")
    Condition <tibblify-error-test_class>
      Error:
      ! Something went wrong with `x`.

# .stop_internal() signals a classed internal error (#388)

    Code
      .stop_internal("Something unexpected happened.", "test_class")
    Condition <tibblify-error-internal-test_class>
      Error:
      ! Something unexpected happened.
      i This is an internal error that was detected in the tibblify package.
        Please report it at <https://github.com/wranglezone/tibblify/issues> with a reprex (<https://tidyverse.org/help/>) and the full backtrace.

# .tibblify_warn() signals a classed warning (#388)

    Code
      .tibblify_warn("Something looks off with {.arg x}.", "test_class")
    Condition <tibblify-warning-test_class>
      Warning:
      Something looks off with `x`.

