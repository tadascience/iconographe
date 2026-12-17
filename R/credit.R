#' Credit Unsplash photographs
#'
#' `unsplash_credit()` credits the photographer and Unsplash, as the API
#' guidelines require wherever a photograph is shown: "Photo by
#' Photographer on Unsplash", with links to the photographer's profile and to
#' Unsplash.
#'
#' `unsplash_markdown()` gives the Markdown of a photograph and its credit,
#' ready for a blog post or a Quarto document. Using a photograph this way
#' registers its use with Unsplash ([unsplash_use()]), unless `track =
#' FALSE`. Its image is hotlinked: the document loads it from Unsplash. The
#' credit is on the line below the image, in the same paragraph, so that
#' Quarto and R Markdown do not show the alternative text as a caption.
#'
#' # Application name
#'
#' Links to Unsplash carry `utm_source=<application>&utm_medium=referral`,
#' where `<application>` is the name of your Unsplash application: the
#' `iconographe.app_name` option, or else the `UNSPLASH_APP_NAME`
#' environment variable. Without either, the links use `"iconographe"`, with
#' a warning once per session.
#'
#' @param photo Photographs, as in the `photo` column of [unsplash_search()],
#'   or their ids. Ids of photographs found in this session need no request,
#'   others take one request each.
#' @param format `"markdown"`, `"html"` or `"text"` (no links).
#' @param width Width of the image in pixels, `NULL` for Unsplash's regular
#'   size (1080 pixels wide). See [unsplash_url()].
#' @param alt Alternative text of the image, one per photograph. By default,
#'   the photograph's alternative text from Unsplash, or its description.
#' @param track Register the use of the photograph with Unsplash.
#' @param mention Mention iconographe after the credit: "Photo by Photographer
#'   on Unsplash, via iconographe". Set the `iconographe.mention` option to
#'   `FALSE` to leave it out everywhere.
#'
#' @returns A character vector with one element per photograph, of class
#'   `iconographe_markdown` for `unsplash_markdown()` and for
#'   `unsplash_credit(format = "markdown")`. It prints as is, and inserts as
#'   is in R Markdown and Quarto documents.
#' @seealso
#'   <https://help.unsplash.com/en/articles/2511315-guideline-attribution>
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_search("conflict bird")
#' unsplash_credit(photos$photo[1])
#' unsplash_markdown(photos$photo[1], width = 800)
unsplash_credit <- function(
  photo,
  format = c("markdown", "html", "text"),
  mention = getOption("iconographe.mention", TRUE)
) {
  check_photo(photo)
  format <- rlang::arg_match(format)
  check_bool(mention)
  photo <- as_photo(photo)

  name <- vctrs::field(photo, "photographer")
  name <- ifelse(is.na(name), vctrs::field(photo, "username"), name)
  profile <- utm(vctrs::field(photo, "profile_url"))
  home <- utm(rep("https://unsplash.com/", length(photo)))

  out <- switch(
    format,
    markdown = paste0(
      "Photo by [",
      escape_markdown(name),
      "](",
      profile,
      ") on [Unsplash](",
      home,
      ")"
    ),
    html = paste0(
      "Photo by <a href=\"",
      escape_html(profile),
      "\">",
      escape_html(name),
      "</a> on <a href=\"",
      escape_html(home),
      "\">Unsplash</a>"
    ),
    text = paste0("Photo by ", name, " on Unsplash")
  )
  if (mention) {
    via <- switch(
      format,
      markdown = paste0("[iconographe](", website, ")"),
      html = paste0("<a href=\"", website, "\">iconographe</a>"),
      text = "iconographe"
    )
    out <- paste0(out, ", via ", via)
  }
  # paste0() makes one string of no photographs.
  out <- out[seq_along(photo)]
  if (format == "markdown") new_markdown(out) else out
}

#' @rdname unsplash_credit
#' @export
unsplash_markdown <- function(
  photo,
  width = NULL,
  alt = NULL,
  track = TRUE,
  mention = getOption("iconographe.mention", TRUE)
) {
  check_photo(photo)
  check_bool(track)
  check_bool(mention)
  if (
    !is.null(alt) &&
      (!is.character(alt) || !length(alt) %in% c(1, length(photo)))
  ) {
    cli::cli_abort(
      "{.arg alt} must be a character vector of length 1 or {length(photo)}."
    )
  }
  photo <- as_photo(photo)
  alt <- alt %||% default_alt(photo)

  url <- if (is.null(width)) {
    vctrs::field(photo, "url_regular")
  } else {
    unsplash_url(photo, width = width)
  }
  credit <- unsplash_credit(photo, format = "markdown", mention = mention)
  # One paragraph, with a line break: Pandoc and Quarto make a figure of an
  # image alone in its paragraph, and show its alternative text as a caption.
  out <- paste0(
    "![",
    escape_markdown(alt),
    "](",
    url,
    ")\\\n",
    credit
  )[seq_along(photo)]

  if (track) {
    unsplash_use(photo)
  }
  new_markdown(out)
}

website <- "https://tada.science/iconographe/"

# Links back to Unsplash carry the application's name, as the API
# guidelines require. Appended to the URL as it is, rather than rebuilt,
# which would encode the @ of profile URLs.
# Printing does not warn about a missing name: producing a credit does.
utm <- function(url, warn = TRUE) {
  app <- utils::URLencode(app_name(warn), reserved = TRUE)
  query <- paste0("utm_source=", app, "&utm_medium=referral")
  sep <- ifelse(grepl("?", url, fixed = TRUE), "&", "?")
  out <- paste0(url, sep, query)
  out[is.na(url)] <- NA_character_
  out
}

app_name <- function(warn = TRUE) {
  app <- getOption("iconographe.app_name")
  if (is.null(app)) {
    app <- Sys.getenv("UNSPLASH_APP_NAME")
  }
  if (!rlang::is_string(app) || !nzchar(app)) {
    if (warn) {
      cli::cli_warn(
        c(
          "No Unsplash application name: links to Unsplash use {.val iconographe}.",
          i = "Set {.envvar UNSPLASH_APP_NAME} to the name of your Unsplash
               application, for example in {.file ~/.Renviron}."
        ),
        .frequency = "once",
        .frequency_id = "iconographe_app_name"
      )
    }
    app <- "iconographe"
  }
  app
}

escape_markdown <- function(x) {
  gsub("([][\\\\*_`<>])", "\\\\\\1", x)
}

escape_html <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

new_markdown <- function(x) {
  structure(x, class = c("iconographe_markdown", "character"))
}

#' @export
print.iconographe_markdown <- function(x, ...) {
  cat(x, sep = "\n\n")
  cat("\n")
  invisible(x)
}

#' @export
format.iconographe_markdown <- function(x, ...) {
  unclass(x)
}

# In R Markdown and Quarto, the Markdown goes into the document as is.
#' @exportS3Method knitr::knit_print
knit_print.iconographe_markdown <- function(x, ...) {
  knitr::asis_output(paste(unclass(x), collapse = "\n\n"))
}
