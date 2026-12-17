# iconographe (development version)

* `unsplash_search()` searches Unsplash photographs, one page or several,
  and returns a tibble with a column of photographs, an `<unsplash_photo>`
  vector (#3, #4). A `sponsor` column names the brand behind sponsored
  photographs.
* Search results print the columns that help to choose a photograph:
  `photo`, `photographer`, `aspect_ratio`, `description` and `created_at`.
  `width`, `height`, `color` and `sponsor` are named below, and `sponsor`
  shows when a photograph is sponsored. The `id` column is gone: `photo`
  prints as the id, and `as.character(photo)` gives it.
* Requests send the access key from `UNSPLASH_ACCESS_KEY` in a header only,
  and turn API errors into classed conditions. `unsplash_rate_limit()`
  reports the remaining requests (#2).
