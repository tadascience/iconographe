# iconographe

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/tadascience/iconographe/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tadascience/iconographe/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

An *iconographe* is the person who finds, clears and credits the pictures
of a publication. iconographe does that job for the photograph at the top
of your blog post or document: search [Unsplash](https://unsplash.com)
from R, preview the results from the console, pick one, and get Markdown
or front matter that credits the photographer.

It simplifies workflows such as the one of the
[tidyverse blog](https://github.com/tidyverse/tidyverse.org), where every
post records its photograph and photographer in its front matter.

iconographe is in early development, and its functions may still change.
The plan is in the [issues](https://github.com/tadascience/iconographe/issues).

iconographe is not affiliated with, or endorsed by, Unsplash.

## Installation

iconographe is not on CRAN yet. Install the development version from
GitHub with [pak](https://pak.r-lib.org/):

```r
# install.packages("pak")
pak::pak("tadascience/iconographe")
```

## Workflow

```r
library(iconographe)

# 1. Register an application at https://unsplash.com/oauth/applications,
#    then put its access key in ~/.Renviron:
#    UNSPLASH_ACCESS_KEY=...

# 2. Search: a tibble with one photograph per row
photos <- unsplash_search("conflict bird", orientation = "landscape")
photos

# 3. Preview a photograph in the Viewer pane or the browser
photos$photo[1] |> unsplash_view()

# 4. Use it: credited Markdown, and the use registered with Unsplash
photos$photo[1] |> unsplash_markdown()

# Or record it in the front matter of a post
photos$photo[1] |> unsplash_front_matter()
```

## Unsplash's API guidelines

iconographe follows the
[Unsplash API guidelines](https://help.unsplash.com/en/articles/2511245-unsplash-api-guidelines)
by design: images are always loaded from Unsplash, photographers are
credited with a link to their profile, previewing never counts as a
download, and choosing a photograph for use is registered with Unsplash.
Your access key stays in your environment and never appears in printed
output or generated documents.
