# front matter records the photograph, its author and its image

    Code
      unsplash_front_matter(photo, track = FALSE)
    Output
      photo:
        url: "https://unsplash.com/photos/a?utm_source=my_blog&utm_medium=referral"
        author: "Photographer a"
    Code
      unsplash_front_matter(photo, "quarto", track = FALSE)
    Output
      image: "https://images.unsplash.com/photo-a?ixid=fakea&w=1080"
      image-alt: "Alternative text of a"
      photo:
        url: "https://unsplash.com/photos/a?utm_source=my_blog&utm_medium=referral"
        author: "Photographer a"
    Code
      unsplash_front_matter(photo, "quarto", width = 1200, alt = "Mine", track = FALSE)
    Output
      image: "https://images.unsplash.com/photo-a?ixid=fakea&w=1200"
      image-alt: "Mine"
      photo:
        url: "https://unsplash.com/photos/a?utm_source=my_blog&utm_medium=referral"
        author: "Photographer a"

# front matter takes one photograph and valid arguments

    Code
      unsplash_front_matter(1)
    Condition
      Error in `unsplash_front_matter()`:
      ! `photo` must be Unsplash photographs or their ids, not a number.
      i Use the photo column of `unsplash_search()`.
    Code
      unsplash_front_matter(c("a", "b"))
    Condition
      Error in `unsplash_front_matter()`:
      ! `photo` must be a single photograph, not 2.
    Code
      unsplash_front_matter(photo)
    Condition
      Error in `unsplash_front_matter()`:
      ! `photo` must be a single photograph, not 2.
    Code
      unsplash_front_matter(photo[1], "jekyll")
    Condition
      Error in `unsplash_front_matter()`:
      ! `format` must be one of "hugodown" or "quarto", not "jekyll".
    Code
      unsplash_front_matter(photo[1], alt = 1)
    Condition
      Error in `unsplash_front_matter()`:
      ! `alt` must be a single string.
    Code
      unsplash_front_matter(photo[1], track = NA)
    Condition
      Error in `unsplash_front_matter()`:
      ! `track` must be `TRUE` or `FALSE`.

