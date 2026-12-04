# informing about unspecified looks good (#38)

    Code
      .spec_inform_unspecified(spec)
    Message
      The spec contains 6 unspecified fields:
      * 1un
      * 1df->2un
      * 1df->2row->3un
      * 1df->2row->3un2
      * 1row->2un2
      * 1row->2un3

---

    Code
      .spec_inform_unspecified(spec, "error")
    Condition <tibblify-error-spec-unspecified>
      Error:
      ! The spec contains 6 unspecified fields:
      * 1un
      * 1df->2un
      * 1df->2row->3un
      * 1df->2row->3un2
      * 1row->2un2
      * 1row->2un3

