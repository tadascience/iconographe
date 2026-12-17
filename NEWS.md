# iconographe (development version)

* `unsplash_search()` searches Unsplash photographs, one page or several,
  and returns a tibble with a column of photographs, an `<unsplash_photo>`
  vector (#3, #4). A `sponsor` column names the brand behind sponsored
  photographs.
* Requests send the access key from `UNSPLASH_ACCESS_KEY` in a header only,
  and turn API errors into classed conditions. `unsplash_rate_limit()`
  reports the remaining requests (#2).
