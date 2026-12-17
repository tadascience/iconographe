
<!-- README.md is generated from README.Rmd. Render it with an access key to
     show results: it makes one search, and registers the use of one photograph. -->

# iconographe

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/tadascience/iconographe/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tadascience/iconographe/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

An *iconographe* is the person who finds, clears and credits the
pictures of a publication. iconographe does that job for the photograph
at the top of your blog post or document: search
[Unsplash](https://unsplash.com) from R, preview the results from the
console, pick one, and get Markdown or front matter that credits the
photographer.

It simplifies workflows such as the one of the [tidyverse
blog](https://github.com/tidyverse/tidyverse.org), where every post
records its photograph and photographer in its front matter.

iconographe is not affiliated with, or endorsed by, Unsplash.

## Installation

iconographe is not on CRAN yet. Install the development version from
GitHub with [pak](https://pak.r-lib.org/):

``` r
# install.packages("pak")
pak::pak("tadascience/iconographe")
```

## Setup

You need a free access key from Unsplash:

1.  Create an account, then an application, at
    <https://unsplash.com/oauth/applications>. Its name must not contain
    “Unsplash”.
2.  Copy its **access key**. iconographe never needs the secret key.
3.  Put both in `~/.Renviron`, for example with
    `usethis::edit_r_environ()`, and restart R:

<!-- -->

    UNSPLASH_ACCESS_KEY=<your access key>
    UNSPLASH_APP_NAME=<the name of your application>

A new application may make 50 requests an hour. `unsplash_rate_limit()`
tells how many are left.

## Find a photograph

``` r
library(iconographe)

photos <- unsplash_search("conflict bird", orientation = "landscape")
photos
```

The results are a tibble, with one photograph per row, to filter and
sort with dplyr. In RStudio, click an id to preview the photograph. Or
see all of them, with their credits:

``` r
unsplash_view(photos$photo)
```

`unsplash_random()` gets random photographs, and `unsplash_photo()` gets
one from its id.

## Use it in a blog post

`unsplash_front_matter()` gives the YAML that records the photograph,
for hugodown sites such as the tidyverse blog. In the console, it also
copies it to the clipboard, if clipr is installed:

``` r
photo <- photos$photo[1]
unsplash_front_matter(photo)
```

For Quarto, `format = "quarto"` adds the image and its alternative text.

`unsplash_markdown()` gives the image and its credit:

``` r
post <- unsplash_markdown(photo, width = 800)
cat(post)
```

In an R Markdown or Quarto document, its result goes into the document
as is, with no need for `cat()`.

See a [complete Quarto
example](https://github.com/tadascience/iconographe/blob/main/inst/examples/post.qmd),
also in `system.file("examples", "post.qmd", package = "iconographe")`.

## Where ids are links

| Console | Clicking an id |
|----|----|
| RStudio | previews the photograph, with `unsplash_view()` |
| iTerm2, Windows Terminal and other terminals with links | opens its page on Unsplash |
| Jupyter, rendered documents | no link |

## Unsplash’s API guidelines

iconographe follows the [Unsplash API
guidelines](https://help.unsplash.com/en/articles/2511245-unsplash-api-guidelines)
by design:

- Images are always loaded from Unsplash.
- Photographers are credited, with a link to their profile.
- Using a photograph is registered with Unsplash, once per session:
  `unsplash_markdown()` and `unsplash_front_matter()` do it for you.
  Searching and previewing never do.
- Your access key stays in your environment. It is only sent to
  Unsplash’s API, and never appears in printed output or generated
  documents.
