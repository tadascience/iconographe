#' Preview Unsplash photographs
#'
#' Shows photographs, with their credit and id, in the Viewer pane of RStudio or
#' Positron, or else in the browser. Several photographs are shown side by
#' side.
#'
#' Previewing is not a use: it never registers a download with Unsplash
#' ([unsplash_use()] does). The images are loaded from Unsplash.
#'
#' # Links in printed tibbles
#'
#' The `photo` column of [unsplash_search()] prints as the ids of the
#' photographs, which are links where the console supports them:
#'
#' * In RStudio, clicking an id previews the photograph with
#'   `unsplash_view()`.
#' * In other consoles with links, such as iTerm2 or Windows Terminal, it
#'   opens the page of the photograph on Unsplash. If yours can run code
#'   from links, `options(cli.hyperlink_run = TRUE)` previews instead.
#' * Elsewhere, as in Jupyter or in rendered documents, the ids are plain
#'   text.
#'
#' See [cli::ansi_has_hyperlink_support()] for how links are detected.
#'
#' Photographs restored from an earlier session, with `readRDS()` or a saved
#' workspace, only print properly once iconographe is loaded: run
#' `library(iconographe)` first. After a call such as
#' `iconographe::unsplash_search()`, it already is.
#'
#' @param photo Photographs, as in the `photo` column of [unsplash_search()],
#'   or their ids. Ids of photographs found in this session need no request,
#'   others take one request each.
#' @param width Width of the images in pixels, `NULL` for Unsplash's regular
#'   size (1080 pixels wide). See [unsplash_url()].
#'
#' @returns The path of the temporary HTML page, invisibly. It is only opened
#'   in interactive sessions.
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_search("conflict bird")
#' unsplash_view(photos$photo[1])
#' unsplash_view(photos$photo)
unsplash_view <- function(photo, width = NULL) {
  if (is.character(photo)) {
    photo <- photos_by_id(photo)
  }
  check_photo(photo)
  if (length(photo) == 0) {
    cli::cli_abort("{.arg photo} must have at least one photograph.")
  }

  # RStudio only shows pages of the session's temporary directory.
  path <- tempfile("iconographe-", fileext = ".html")
  writeLines(enc2utf8(view_page(photo, width)), path, useBytes = TRUE)
  if (rlang::is_interactive()) {
    open_page(path)
  }
  invisible(path)
}

open_page <- function(path) {
  viewer <- getOption("viewer")
  if (is.function(viewer)) {
    viewer(path)
  } else {
    utils::browseURL(path)
  }
}

view_page <- function(photo, width = NULL) {
  if (is.null(width)) {
    url <- vctrs::field(photo, "url_regular")
  } else {
    url <- unsplash_url(photo, width = width)
  }
  alt <- default_alt(photo)

  figures <- paste0(
    "<figure>\n",
    "<img src=\"",
    escape_html(url),
    "\" alt=\"",
    escape_html(alt),
    "\">\n",
    "<figcaption>",
    unsplash_credit(photo, format = "html", mention = FALSE),
    "<br><span class=\"id\">photo id: ",
    escape_html(vctrs::field(photo, "id")),
    "</span></figcaption>\n",
    "</figure>"
  )
  c(
    "<!DOCTYPE html>",
    "<html lang=\"en\">",
    "<head>",
    "<meta charset=\"utf-8\">",
    "<title>Unsplash photographs</title>",
    # Links leave the Viewer pane for the browser.
    "<base target=\"_blank\">",
    "<style>",
    "body { margin: 1rem; font-family: sans-serif; display: grid; gap: 1rem;",
    if (length(photo) > 1) {
      "  grid-template-columns: repeat(auto-fill, minmax(16rem, 1fr));"
    },
    "}",
    "figure { margin: 0; }",
    "img { max-width: 100%; height: auto; }",
    "figcaption { font-size: 0.85rem; margin-top: 0.25rem; }",
    ".id { color: #6c757d; }",
    "</style>",
    "</head>",
    "<body>",
    figures,
    "</body>",
    "</html>"
  )
}

# The photographs seen in this session, by id, so that clicking one in a
# printed tibble previews it without a request.
the$seen <- new.env(parent = emptyenv())

remember_photos <- function(photo) {
  ids <- vctrs::field(photo, "id")
  for (i in which(is_photo_id(ids))) {
    assign(ids[[i]], photo[i], envir = the$seen)
  }
  invisible(photo)
}

photos_by_id <- function(ids, call = rlang::caller_env()) {
  bad <- ids[!is_photo_id(ids)]
  if (length(bad) > 0) {
    cli::cli_abort(
      "{.val {bad[[1]]}} is not the id of a photograph.",
      call = call
    )
  }
  photos <- lapply(ids, function(id) {
    if (!exists(id, envir = the$seen, inherits = FALSE)) {
      req <- unsplash_request(c("photos", id), call = call)
      body <- rlang::try_fetch(
        unsplash_perform(req, call = call)$body,
        iconographe_error_not_found = function(cnd) {
          # Say which one: there may be several.
          cli::cli_abort(
            "No photograph with id {.val {id}} on Unsplash.",
            class = setdiff(class(cnd), c("rlang_error", "error", "condition")),
            status = cnd$status,
            call = call
          )
        }
      )
      # Its id may differ from the one asked, when that is a page's slug.
      return(remember_photos(photos_from_json(list(body))))
    }
    get(id, envir = the$seen, inherits = FALSE)
  })
  vctrs::vec_c(!!!photos, .ptype = new_unsplash_photo())
}

# Ids go into URLs and into the code of links: only their own alphabet is
# accepted.
is_photo_id <- function(x) {
  !is.na(x) & grepl("^[A-Za-z0-9_-]+$", x)
}
