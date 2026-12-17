# a missing photograph is named

    Code
      unsplash_photo(c("a", "nope"))
    Condition
      Error in `unsplash_photo()`:
      ! No photograph with id "nope" on Unsplash.

# invalid arguments are refused before any request

    Code
      unsplash_photo(1)
    Condition
      Error in `unsplash_photo()`:
      ! `id` must be a character vector of ids, not a number.
    Code
      unsplash_photo("random?count=30")
    Condition
      Error in `unsplash_photo()`:
      ! "random?count=30" is not the id of a photograph.
    Code
      unsplash_random(31)
    Condition
      Error in `unsplash_random()`:
      ! `n` must be a whole number between 1 and 30.
    Code
      unsplash_random(query = "bird", topics = "nature")
    Condition
      Error in `unsplash_random()`:
      ! `query` can't be combined with `collections` or `topics`.
    Code
      unsplash_random(orientation = "square")
    Condition
      Error in `unsplash_random()`:
      ! `orientation` must be one of "landscape", "portrait", or "squarish", not "square".
      i Did you mean "squarish"?
    Code
      unsplash_random(1, "bird")
    Condition
      Error in `unsplash_random()`:
      ! `...` must be empty.
      x Problematic argument:
      * ..1 = "bird"
      i Did you forget to name an argument?

# invalid ids and arguments are refused before any request

    Code
      unsplash_markdown("../me")
    Condition
      Error in `unsplash_markdown()`:
      ! "../me" is not the id of a photograph.
    Code
      unsplash_credit(NA_character_)
    Condition
      Error in `unsplash_credit()`:
      ! NA is not the id of a photograph.
    Code
      unsplash_use("a b")
    Condition
      Error in `unsplash_use()`:
      ! "a b" is not the id of a photograph.
    Code
      unsplash_url("a", width = 0)
    Condition
      Error in `unsplash_url()`:
      ! `width` must be a whole number between 1 and 10000.
    Code
      unsplash_markdown("a", alt = 1)
    Condition
      Error in `unsplash_markdown()`:
      ! `alt` must be a character vector of length 1 or 1.
    Code
      unsplash_front_matter("a", track = NA)
    Condition
      Error in `unsplash_front_matter()`:
      ! `track` must be `TRUE` or `FALSE`.

