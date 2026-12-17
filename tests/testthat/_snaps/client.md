# a missing key is an authentication error that says how to set it

    Code
      unsplash_search("cats")
    Condition
      Error in `unsplash_search()`:
      ! No Unsplash access key.
      i Register an application at <https://unsplash.com/oauth/applications>, then set `UNSPLASH_ACCESS_KEY` to its access key, for example in '~/.Renviron'.

# API errors become classed conditions with the API's messages

    Code
      unsplash_search("cats")
    Condition
      Error in `unsplash_search()`:
      ! Not found on Unsplash (HTTP 404).
      x Couldn't find {thing}

# an exceeded rate limit is recognised, in JSON or text

    Code
      unsplash_search("cats")
    Condition
      Error in `unsplash_search()`:
      ! Unsplash's rate limit is exceeded.
      i Demo applications may make 50 requests an hour. Try again later.

