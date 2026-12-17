# iconographe (development version)

* `unsplash_credit()` and `unsplash_markdown()` mention iconographe after the
  credit. `mention = FALSE`, or the `iconographe.mention` option, leaves it
  out.
* `unsplash_photo()` gets photographs by id, and `unsplash_random()` random
  photographs, all or matching some criteria (#5).
* `unsplash_front_matter()` gives the YAML that records a photograph and its
  photographer in a blog post, for hugodown sites such as the tidyverse blog
  or for Quarto, and registers its use with Unsplash (#11).
* `unsplash_view()` previews photographs with their credit and id, in the
  Viewer pane or the browser, without registering a download (#7).
* The ids of photographs in printed search results are links where the
  console supports them: they preview the photograph in RStudio, and open
  its page on Unsplash elsewhere (#6).
* `unsplash_markdown()` gives the Markdown of a photograph, hotlinked from
  Unsplash, and its credit, and registers its use with Unsplash. It inserts as
  is in R Markdown and Quarto documents (#9).
* `unsplash_credit()` credits the photographer and Unsplash, in Markdown, HTML
  or text, with links carrying the name of your Unsplash application
  (`UNSPLASH_APP_NAME`) (#9).
* `unsplash_use()` registers the use of photographs with Unsplash, once per
  session, as the API guidelines require. The key is only ever sent to the
  API (#10).
* `unsplash_url()` builds resized or converted image URLs, keeping the `ixid`
  parameter (#8).
* `unsplash_search()` searches Unsplash photographs, one page or several,
  and returns a tibble with a column of photographs, an `<unsplash_photo>`
  vector (#3, #4). A `sponsor` column names the brand behind sponsored
  photographs.
* Search results print the columns that help to choose a photograph:
  `photo`, `photographer`, `aspect_ratio`, `description` and `created_at`.
  `width`, `height`, `color` and `sponsor` are named below, and `sponsor`
  shows when a photograph is sponsored. `as.character()` gives the ids of
  photographs.
* Requests send the access key from `UNSPLASH_ACCESS_KEY` in a header only,
  and turn API errors into classed conditions. `unsplash_rate_limit()`
  reports the remaining requests (#2).
