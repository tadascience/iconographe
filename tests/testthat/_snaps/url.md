# URLs need photographs and valid parameters, and make no request

    Code
      unsplash_url(1)
    Condition
      Error in `unsplash_url()`:
      ! `photo` must be Unsplash photographs or their ids, not a number.
      i Use the photo column of `unsplash_search()`.
    Code
      unsplash_url(photo, width = 0)
    Condition
      Error in `unsplash_url()`:
      ! `width` must be a whole number between 1 and 10000.
    Code
      unsplash_url(photo, fit = "cover")
    Condition
      Error in `unsplash_url()`:
      ! `fit` must be one of "crop", "clip", "max", or "fill", not "cover".
    Code
      unsplash_url(photo, format = "gif")
    Condition
      Error in `unsplash_url()`:
      ! `format` must be one of "auto", "jpg", "png", "webp", or "avif", not "gif".
      i Did you mean "avif"?

