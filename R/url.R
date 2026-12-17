#' Image URLs of Unsplash photographs
#'
#' Builds the URL of an image of each photograph, resized or converted by
#' Unsplash's image service. Images must be shown from these URLs, which
#' Unsplash calls hotlinking: never from a copy.
#'
#' The URLs start from the photograph's raw image and keep its query
#' parameters, `ixid` in particular, as the API guidelines require.
#'
#' @param photo Photographs, as in the `photo` column of [unsplash_search()],
#'   or their ids. Ids of photographs found in this session need no request,
#'   others take one request each.
#' @param width,height Size in pixels. Give one to keep the aspect ratio.
#' @param fit How the image fits `width` and `height` when both are given:
#'   `"crop"` (fills the size, cutting what overflows), `"clip"` (fits within
#'   it), `"max"` (like `"clip"`, never enlarging) or `"fill"`. `NULL`, the
#'   default, leaves it to Unsplash.
#' @param crop Which part to keep with `fit = "crop"`: one or several of
#'   `"top"`, `"bottom"`, `"left"`, `"right"`, `"faces"`, `"focalpoint"`,
#'   `"edges"` and `"entropy"`.
#' @param format `"auto"` for the best format the browser accepts, or
#'   `"jpg"`, `"png"`, `"webp"` or `"avif"`. `NULL` keeps Unsplash's default.
#' @param quality Compression quality, from 1 to 100.
#' @param dpr Device pixel ratio, from 1 to 5: `dpr = 2` with `width = 800`
#'   gives a 1600 pixels wide image for 800 pixels of a high density screen.
#'
#' @returns A character vector of URLs, one per photograph.
#' @seealso
#'   <https://unsplash.com/documentation#dynamically-resizable-images>
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_search("conflict bird")
#' unsplash_url(photos$photo[1], width = 800)
#' unsplash_url(photos$photo[1], width = 400, height = 400, fit = "crop")
unsplash_url <- function(
  photo,
  width = NULL,
  height = NULL,
  fit = NULL,
  crop = NULL,
  format = NULL,
  quality = NULL,
  dpr = NULL
) {
  check_photo(photo)
  if (!is.null(width)) {
    check_count(width, max = 10000)
  }
  if (!is.null(height)) {
    check_count(height, max = 10000)
  }
  if (!is.null(fit)) {
    fit <- rlang::arg_match(fit, c("crop", "clip", "max", "fill"))
  }
  if (!is.null(crop)) {
    crop <- rlang::arg_match(crop, crops, multiple = TRUE)
    crop <- paste(crop, collapse = ",")
  }
  if (!is.null(format)) {
    format <- rlang::arg_match(format, c("auto", "jpg", "png", "webp", "avif"))
  }
  if (!is.null(quality)) {
    check_count(quality, max = 100)
  }
  if (!is.null(dpr)) {
    check_count(dpr, max = 5)
  }
  photo <- as_photo(photo)

  params <- list(
    w = width,
    h = height,
    fit = fit,
    crop = crop,
    fm = if (!is.null(format) && format != "auto") format,
    auto = if (identical(format, "auto")) "format",
    q = quality,
    dpr = dpr
  )
  params <- params[!vapply(params, is.null, logical(1))]

  raw <- vctrs::field(photo, "url_raw")
  out <- vapply(
    raw,
    function(url) {
      if (is.na(url)) {
        return(NA_character_)
      }
      if (length(params) == 0) {
        return(url)
      }
      httr2::url_modify_query(url, !!!params, .multi = "error")
    },
    character(1),
    USE.NAMES = FALSE
  )
  out
}

crops <- c(
  "top",
  "bottom",
  "left",
  "right",
  "faces",
  "focalpoint",
  "edges",
  "entropy"
)

# Photographs, or ids of photographs. Functions call it before checking their
# other arguments, and as_photo() after: getting an id may take a request.
check_photo <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!is_unsplash_photo(x) && !is.character(x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be Unsplash photographs or their ids, not {.obj_type_friendly {x}}.",
        i = "Use the {.field photo} column of {.fn unsplash_search}."
      ),
      call = call
    )
  }
}

as_photo <- function(x, call = rlang::caller_env()) {
  if (is.character(x)) photos_by_id(x, call = call) else x
}
