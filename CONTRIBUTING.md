# Developing iconographe

Follow the [tidyverse style guide](https://style.tidyverse.org/) for R
code and the workflows in [R Packages](https://r-pkgs.org/) for package
development. Format R code with [Air](https://posit-dev.github.io/air/)
(`air format .`); CI checks it.

- Use roxygen2 with Markdown for documentation. Regenerate and commit
  `man/` and `NAMESPACE` when their source changes.
- Write focused testthat tests for each function as it is added. Tests
  run without network access or credentials: HTTP responses are mocked.
- Keep runtime dependencies lean.
- Run R with English messages (`LANGUAGE=en`).
- Run `R CMD check --as-cran` on a built source tarball before release.
