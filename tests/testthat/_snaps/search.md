# search checks its arguments before any request

    Code
      unsplash_search(c("a", "b"))
    Condition
      Error in `unsplash_search()`:
      ! `query` must be a single, non-empty string.
    Code
      unsplash_search("cats", orientation = "wide")
    Condition
      Error in `unsplash_search()`:
      ! `orientation` must be one of "landscape", "portrait", or "squarish", not "wide".
    Code
      unsplash_search("cats", color = "pink")
    Condition
      Error in `unsplash_search()`:
      ! `color` must be one of "black_and_white", "black", "white", "yellow", "orange", "red", "purple", "magenta", "green", "teal", or "blue", not "pink".
    Code
      unsplash_search("cats", per_page = 50)
    Condition
      Error in `unsplash_search()`:
      ! `per_page` must be a whole number between 1 and 30.
    Code
      unsplash_search("cats", pages = 0)
    Condition
      Error in `unsplash_search()`:
      ! `pages` must be a whole number, at least 1.
    Code
      unsplash_search("cats", "landscape")
    Condition
      Error in `unsplash_search()`:
      ! `...` must be empty.
      x Problematic argument:
      * ..1 = "landscape"
      i Did you forget to name an argument?

