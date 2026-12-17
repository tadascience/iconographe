#' Front matter for a blog post
#'
#' Gives the YAML that records a photograph and its photographer, to paste in
#' the front matter of a post, and registers the use of the photograph with
#' Unsplash ([unsplash_use()]), unless `track = FALSE`.
#'
#' # Formats
#'
#' `"hugodown"` is the `photo` block of the
#' [tidyverse blog](https://github.com/tidyverse/tidyverse.org), whose site
#' makes the credit from it:
#'
#' ```yaml
#' photo:
#'   url: "https://unsplash.com/photos/..."
#'   author: "Photographer"
#' ```
#'
#' `"quarto"` adds `image` and `image-alt`, which Quarto uses in listings and
#' social cards. The image is hotlinked: it is loaded from Unsplash. Quarto
#' does not show the credit: add [unsplash_credit()] to the post.
#'
#' The link to the page of the photograph carries the name of your Unsplash
#' application, see [unsplash_credit()].
#'
#' @param photo A single photograph, as in the `photo` column of
#'   [unsplash_search()], or its id. The id of a photograph found in this
#'   session needs no request, another takes one.
#' @param format `"hugodown"` or `"quarto"`.
#' @param width Width of the image in pixels, `NULL` for Unsplash's regular
#'   size (1080 pixels wide). Only for `"quarto"`.
#' @param alt Alternative text of the image. By default, the photograph's
#'   alternative text from Unsplash, or its description. Only for `"quarto"`.
#' @param track Register the use of the photograph with Unsplash.
#' @param copy Copy the front matter to the clipboard, when the clipr package
#'   is installed and there is a clipboard. By default, only in interactive
#'   sessions.
#'
#' @returns The front matter, without its `---` fences, as a string that
#'   prints as is.
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_search("conflict bird")
#' unsplash_front_matter(photos$photo[1])
#' unsplash_front_matter(photos$photo[1], format = "quarto", width = 1200)
unsplash_front_matter <- function(
  photo,
  format = c("hugodown", "quarto"),
  width = NULL,
  alt = NULL,
  track = TRUE,
  copy = rlang::is_interactive()
) {
  check_photo(photo)
  if (length(photo) != 1) {
    cli::cli_abort(
      "{.arg photo} must be a single photograph, not {length(photo)}."
    )
  }
  format <- rlang::arg_match(format)
  check_bool(track)
  check_bool(copy)
  if (!is.null(alt)) {
    if (!rlang::is_string(alt)) {
      cli::cli_abort("{.arg alt} must be a single string.")
    }
  }
  photo <- as_photo(photo)

  name <- coalesce_chr(
    vctrs::field(photo, "photographer"),
    vctrs::field(photo, "username")
  )
  lines <- c(
    "photo:",
    yaml_field("  url", utm(vctrs::field(photo, "page_url"))),
    yaml_field("  author", name)
  )
  if (format == "quarto") {
    if (is.null(width)) {
      url <- vctrs::field(photo, "url_regular")
    } else {
      url <- unsplash_url(photo, width = width)
    }
    lines <- c(
      yaml_field("image", url),
      yaml_field("image-alt", alt %||% default_alt(photo)),
      lines
    )
  }
  out <- structure(
    paste(lines, collapse = "\n"),
    class = c("iconographe_front_matter", "character")
  )

  if (track) {
    unsplash_use(photo)
  }
  if (copy) {
    copy_text(out)
  }
  out
}

# Always quoted: names and descriptions may hold anything YAML gives a
# meaning to, such as ": ", "#" or "no".
yaml_field <- function(key, value) {
  value <- gsub("\\", "\\\\", value, fixed = TRUE)
  value <- gsub("\"", "\\\"", value, fixed = TRUE)
  value <- gsub("[[:space:][:cntrl:]]+", " ", value)
  paste0(key, ": \"", value, "\"")
}

copy_text <- function(x) {
  if (!rlang::is_installed("clipr") || !clipr::clipr_available()) {
    return(invisible(FALSE))
  }
  clipr::write_clip(unclass(x), object_type = "character")
  cli::cli_inform(c(v = "Front matter copied to the clipboard."))
  invisible(TRUE)
}

#' @export
print.iconographe_front_matter <- function(x, ...) {
  cat(x, "\n", sep = "")
  invisible(x)
}

#' @export
format.iconographe_front_matter <- function(x, ...) {
  unclass(x)
}
