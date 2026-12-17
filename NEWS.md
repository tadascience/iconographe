# iconographe 0.1.0

First release.

## Find photographs

* `unsplash_search()` searches Unsplash. `unsplash_photo()` gets photographs
  by id, and `unsplash_random()` at random. They return a tibble with a column
  of photographs, whose ids are links where the console supports them.
* `unsplash_view()` previews photographs in the Viewer pane or the browser.

## Use them

These functions take photographs, or their ids.

* `unsplash_markdown()` gives the Markdown of a photograph and its credit,
  which inserts as is in R Markdown and Quarto documents.
* `unsplash_credit()` credits the photographer and Unsplash, in Markdown, HTML
  or text.
* `unsplash_front_matter()` gives the YAML that records a photograph in a blog
  post, for hugodown or Quarto.
* `unsplash_url()` gives the address of a resized, cropped or converted image.
* `unsplash_use()` registers the use of a photograph with Unsplash, as its API
  guidelines require. `unsplash_markdown()` and `unsplash_front_matter()` call
  it.

## Access

* The access key comes from the `UNSPLASH_ACCESS_KEY` environment variable, and
  is only sent to Unsplash's API. `unsplash_rate_limit()` tells how many
  requests are left.
