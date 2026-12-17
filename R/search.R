#' Search Unsplash photographs
#'
#' Searches Unsplash and returns a tibble with one row per photograph. The
#' `photo` column holds the photographs themselves, to preview, credit and
#' use with the other functions of the package; the other columns help to
#' explore them.
#'
#' Searching never registers a download with Unsplash: only choosing a
#' photograph for use does.
#'
#' @param query Search terms.
#' @param ... These dots are for future extensions and must be empty.
#' @param orientation Only photographs of this orientation: `"landscape"`,
#'   `"portrait"` or `"squarish"`. `NULL`, the default, for all.
#' @param color Only photographs of this colour: `"black_and_white"`,
#'   `"black"`, `"white"`, `"yellow"`, `"orange"`, `"red"`, `"purple"`,
#'   `"magenta"`, `"green"`, `"teal"` or `"blue"`. `NULL` for all.
#' @param order_by `"relevant"` (the default) or `"latest"`.
#' @param content_filter `"low"` (the default) or `"high"`, which leaves out
#'   more photographs that may not suit every audience.
#' @param collections Only photographs in these collections: a character
#'   vector of collection ids.
#' @param per_page Number of photographs per page, at most 30.
#' @param page First page to fetch.
#' @param pages Number of pages to fetch. Each page is a request: demo
#'   applications may make 50 requests an hour.
#'
#' @returns A tibble with one row per photograph and columns:
#'   * `photo`: the photographs, an `<unsplash_photo>` vector. They print as
#'     their ids, with links where the console supports them (see
#'     [unsplash_view()]). `as.character()` gives the ids.
#'   * `photographer`: the name of the photographer.
#'   * `aspect_ratio`: width divided by height: above 1 for landscape.
#'   * `description`: the photographer's description, or else Unsplash's
#'     alternative text.
#'   * `created_at`: when the photograph was published.
#'   * `width`, `height`: dimensions of the original, in pixels.
#'   * `color`: the dominant colour, as a hexadecimal code.
#'   * `sponsor`: the brand that sponsors the photograph, or `NA`. Unsplash
#'     mixes sponsored photographs into search results; leave them out with
#'     `dplyr::filter(photos, is.na(sponsor))`.
#'
#'   The last four columns are left out of the printout, and named below it,
#'   to leave room for the description; `sponsor` shows when a photograph is
#'   sponsored. Columns you add always show, and so do all columns once you
#'   select some.
#'
#'   Its `total` attribute is the number of photographs matching the query.
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' unsplash_search("conflict bird", orientation = "landscape")
unsplash_search <- function(
  query,
  ...,
  orientation = NULL,
  color = NULL,
  order_by = c("relevant", "latest"),
  content_filter = c("low", "high"),
  collections = NULL,
  per_page = 10,
  page = 1,
  pages = 1
) {
  rlang::check_dots_empty()
  check_string(query)
  if (!is.null(orientation)) {
    orientation <- rlang::arg_match(orientation, orientations)
  }
  if (!is.null(color)) {
    color <- rlang::arg_match(color, colors)
  }
  order_by <- rlang::arg_match(order_by)
  content_filter <- rlang::arg_match(content_filter)
  check_count(per_page, max = 30)
  check_count(page)
  check_count(pages)
  if (!is.null(collections)) {
    collections <- paste(collections, collapse = ",")
  }

  results <- list()
  total <- 0L
  last <- page + pages - 1
  for (p in seq(page, last)) {
    req <- unsplash_request(
      "search/photos",
      query = query,
      page = p,
      per_page = per_page,
      order_by = order_by,
      content_filter = content_filter,
      orientation = orientation,
      color = color,
      collections = collections
    )
    body <- unsplash_perform(req)$body
    total <- as.integer(body$total %||% 0L)
    results <- c(results, body$results)
    total_pages <- as.integer(body$total_pages %||% 0L)
    if (p >= total_pages) {
      break
    }
  }

  out <- photos_tibble(remember_photos(photos_from_json(results)))
  attr(out, "total") <- total
  out
}

orientations <- c("landscape", "portrait", "squarish")

colors <- c(
  "black_and_white",
  "black",
  "white",
  "yellow",
  "orange",
  "red",
  "purple",
  "magenta",
  "green",
  "teal",
  "blue"
)

check_string <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_string(x) || !nzchar(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a single, non-empty string.",
      call = call
    )
  }
}

check_count <- function(
  x,
  max = Inf,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  ok <- rlang::is_scalar_integerish(x) && !is.na(x) && x >= 1 && x <= max
  if (!ok) {
    if (is.finite(max)) {
      msg <- "{.arg {arg}} must be a whole number between 1 and {max}."
    } else {
      msg <- "{.arg {arg}} must be a whole number, at least 1."
    }
    cli::cli_abort(msg, call = call)
  }
}

check_bool <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort("{.arg {arg}} must be `TRUE` or `FALSE`.", call = call)
  }
}
