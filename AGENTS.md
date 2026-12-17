# iconographe

R package that helps include an Unsplash photograph in a blog post or
document: search, preview from the console, credit, and register use.
Searching and previewing serve that goal; the package is not a general
Unsplash client. Not affiliated with Unsplash.

## Build and test

Run R with English messages:

```sh
LANGUAGE=en Rscript -e 'devtools::document(); devtools::test()'
LANGUAGE=en R CMD build . && LANGUAGE=en R CMD check --as-cran iconographe_*.tar.gz
air format .
```

## Conventions

- Tidyverse style, roxygen2 with Markdown, testthat 3e, native pipe.
- httr2 for HTTP, tibble for results, vctrs and pillar for the photo
  vector, cli for messages and hyperlinks.
- Functions are prefixed `unsplash_`, which names the source. Names and
  signatures are proposals until the maintainer agrees them.
- Tests never need network access or credentials: mock HTTP responses
  with fabricated fixtures.
- Reviews, checks and agents never call the live Unsplash API, and never
  read the maintainer's key. Run R with `--vanilla` or with
  `UNSPLASH_ACCESS_KEY` set to an empty value, so that `~/.Renviron` is not
  used and examples skip. Only the maintainer runs live checks, or asks
  for them.

## Unsplash API invariants

Sources: <https://unsplash.com/documentation>, the API guidelines
<https://help.unsplash.com/en/articles/2511245-unsplash-api-guidelines>
and terms <https://unsplash.com/api-terms>.

- The access key comes from `UNSPLASH_ACCESS_KEY`, is sent only in the
  `Authorization: Client-ID` header, never as a `client_id` query
  parameter, and never appears in printed output, errors or generated
  documents.
- Hotlinking: every displayed or embedded image uses the URLs the API
  returned (`urls.*`). Transformed URLs (imgix `w`, `h`, `fit`, ...)
  keep the `ixid` parameter.
- Download tracking: choosing a photograph for use (generating its
  Markdown or front matter, or calling `unsplash_use()`) requests
  `links.download_location`, authorised. Searching, printing, formatting
  and previewing never do.
- Printing, formatting and subsetting photo objects make no requests.
- Attribution: "Photo by <photographer> on Unsplash", linking the
  photographer's profile and Unsplash, both with
  `utm_source=<application name>&utm_medium=referral`.
- Rate limits are low (50 requests an hour for a demo application):
  fetch one page unless asked for more, and report the remaining quota.
- No Unsplash logo, and nothing suggesting Unsplash endorses the package.
