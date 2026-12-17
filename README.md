
<!-- README.md is generated from README.Rmd. Render it with an access key to
     show results: it makes one search, and registers the use of one photograph. -->

# iconographe <img src="man/figures/logo.svg" align="right" height="139" alt="" />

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

Install iconographe from CRAN, with [pak](https://pak.r-lib.org/):

``` r
# install.packages("pak")
pak::pak("iconographe")
```

Or install the development version from GitHub:

``` r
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
#> # A tibble: 10 × 9
#>    photo       photographer     aspect_ratio description                         created_at         
#>    <unsplash>  <chr>                   <dbl> <chr>                               <dttm>             
#>  1 _oNISBwMTwo Glen Carrie              1.5  Birds of a feather                  2018-01-14 09:48:29
#>  2 VYEBlG63bwc David Clode              1.50 Squabbling Welcome Swallows. Trini… 2023-06-26 03:32:24
#>  3 GprwK4uWFfs K V S T                  1.5  a flock of birds sitting on top of… 2021-01-15 06:10:18
#>  4 -kxZRvp9yeI Joshua J. Cotten         1.50 A fledgling couch's kingbird seeks… 2020-08-23 21:06:07
#>  5 RyJAmuH9GMk David Clode              1.5  A Scarlet Macaw and a Blue and Gol… 2025-06-07 01:50:27
#>  6 6zR3rFwom1s Sheila C                 1.5  Two seagulls standing on a pattern… 2025-09-21 07:59:25
#>  7 rf2Z1dsQCT4 Zoha Gohar               1.50 They cannot take it anymore.        2025-11-22 16:17:55
#>  8 8DiPXdXoN_8 shraga kopstein          1.50 Here are two pigeons that where bo… 2025-10-29 20:09:15
#>  9 YFsOvrFacxk Erwin Bosman             1.50 Two aggressive roosters engaged in… 2026-08-11 16:23:13
#> 10 x5I4ccYSYwM Sonar Shack              1.34 Red cardinal and dark bird with sp… 2026-07-08 13:39:54
#> # Also: width, height, color, sponsor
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
#> photo:
#>   url: "https://unsplash.com/photos/three-birds-on-a-wire-_oNISBwMTwo?utm_source=iconographe&utm_medium=referral"
#>   author: "Glen Carrie"
```

For Quarto, `format = "quarto"` adds the image and its alternative text.

`unsplash_markdown()` gives the image and its credit:

``` r
post <- unsplash_markdown(photo, width = 800)
cat(post)
#> ![Three small birds perched together on a thin wire against a white background](https://images.unsplash.com/photo-1515923152115-758a6b16f35e?ixid=M3wxMTY1ODMyfDB8MXxzZWFyY2h8MXx8Y29uZmxpY3QlMjBiaXJkfGVufDB8MHx8fDE3OTc0OTQxNDh8MA&ixlib=rb-4.1.0&w=800)\
#> Photo by [Glen Carrie](https://unsplash.com/@glencarrie?utm_source=iconographe&utm_medium=referral) on [Unsplash](https://unsplash.com/?utm_source=iconographe&utm_medium=referral), via [iconographe](https://tada.science/iconographe/)
```

In an R Markdown or Quarto document, its result goes into the document
as is, with no need for `cat()`.

![Three small birds perched together on a thin wire against a white
background](https://images.unsplash.com/photo-1515923152115-758a6b16f35e?ixid=M3wxMTY1ODMyfDB8MXxzZWFyY2h8MXx8Y29uZmxpY3QlMjBiaXJkfGVufDB8MHx8fDE3OTc0OTQxNDh8MA&ixlib=rb-4.1.0&w=800)\
Photo by [Glen
Carrie](https://unsplash.com/@glencarrie?utm_source=iconographe&utm_medium=referral)
on
[Unsplash](https://unsplash.com/?utm_source=iconographe&utm_medium=referral),
via [iconographe](https://tada.science/iconographe/)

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
