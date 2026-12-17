# Photographs as a vctrs record. Its fields hold everything needed to show,
# credit and use a photograph offline: formatting, printing and subsetting
# never make a request.

photo_fields <- list(
  id = character(),
  slug = character(),
  description = character(),
  alt_description = character(),
  width = integer(),
  height = integer(),
  color = character(),
  blur_hash = character(),
  created_at = as.POSIXct(character(), tz = "UTC"),
  photographer = character(),
  username = character(),
  profile_url = character(),
  sponsor = character(),
  page_url = character(),
  download_location = character(),
  url_raw = character(),
  url_full = character(),
  url_regular = character(),
  url_small = character(),
  url_thumb = character()
)

new_unsplash_photo <- function(fields = photo_fields) {
  vctrs::new_rcrd(fields, class = "unsplash_photo")
}

# Photographs from the photo objects of the API, as parsed JSON lists.
photos_from_json <- function(x) {
  chr <- function(...) pluck_chr(x, ...)
  int <- function(...) pluck_int(x, ...)

  new_unsplash_photo(list(
    id = chr("id"),
    slug = chr("slug"),
    description = chr("description"),
    alt_description = chr("alt_description"),
    width = int("width"),
    height = int("height"),
    color = chr("color"),
    blur_hash = chr("blur_hash"),
    created_at = parse_time(chr("created_at")),
    photographer = chr("user", "name"),
    username = chr("user", "username"),
    profile_url = chr("user", "links", "html"),
    sponsor = chr("sponsorship", "sponsor", "name"),
    page_url = chr("links", "html"),
    download_location = chr("links", "download_location"),
    url_raw = chr("urls", "raw"),
    url_full = chr("urls", "full"),
    url_regular = chr("urls", "regular"),
    url_small = chr("urls", "small"),
    url_thumb = chr("urls", "thumb")
  ))
}

pluck_one <- function(x, path) {
  for (name in path) {
    if (!is.list(x) || is.null(x[[name]])) {
      return(NULL)
    }
    x <- x[[name]]
  }
  x
}

pluck_chr <- function(x, ...) {
  path <- c(...)
  vapply(
    x,
    function(item) {
      value <- pluck_one(item, path)
      if (is.null(value) || length(value) != 1) {
        NA_character_
      } else {
        as.character(value)
      }
    },
    character(1)
  )
}

pluck_int <- function(x, ...) {
  path <- c(...)
  vapply(
    x,
    function(item) {
      value <- pluck_one(item, path)
      if (is.null(value) || length(value) != 1) {
        NA_integer_
      } else {
        as.integer(value)
      }
    },
    integer(1)
  )
}

parse_time <- function(x) {
  # The API writes times as 2016-05-03T11:00:28-04:00.
  x <- sub("([+-]\\d{2}):(\\d{2})$", "\\1\\2", x)
  x <- sub("Z$", "+0000", x)
  as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%OS%z", tz = "UTC")
}

#' @export
format.unsplash_photo <- function(x, ...) {
  vctrs::field(x, "id")
}

#' @exportS3Method vctrs::obj_print_data
obj_print_data.unsplash_photo <- function(x, ...) {
  if (length(x) == 0) {
    return(invisible(x))
  }
  out <- paste0(
    vctrs::field(x, "id"),
    ifelse(
      is.na(vctrs::field(x, "photographer")),
      "",
      paste0(" by ", vctrs::field(x, "photographer"))
    )
  )
  cat(paste0("[", seq_along(out), "] ", out), sep = "\n")
  invisible(x)
}

# The ids, as links where the console supports them.
#' @exportS3Method pillar::pillar_shaft
pillar_shaft.unsplash_photo <- function(x, ...) {
  pillar::new_pillar_shaft_simple(photo_links(x), align = "left")
}

# Links run unsplash_view() where the console runs code (RStudio), or else
# open the page of the photograph. They carry its id only.
photo_links <- function(photo) {
  out <- format(photo)
  types <- cli::ansi_hyperlink_types()

  if (isTRUE(as.logical(types$run))) {
    # Photographs may come from a file: the click still needs no request.
    remember_photos(photo)
    ok <- is_photo_id(out)
    out[ok] <- vapply(
      paste0("[", out[ok], "](iconographe::unsplash_view(\"", out[ok], "\"))"),
      function(link) as.character(cli::format_inline("{.run {link}}")),
      character(1)
    )
  } else if (isTRUE(types$href)) {
    page <- vctrs::field(photo, "page_url")
    ok <- grepl("^https://unsplash\\.com/[^[:space:][:cntrl:]]*$", page)
    out[ok] <- cli::style_hyperlink(out[ok], utm(page[ok], warn = FALSE))
  }
  out
}

#' @exportS3Method vctrs::vec_ptype_abbr
vec_ptype_abbr.unsplash_photo <- function(x, ...) {
  "unsplash"
}

#' @exportS3Method vctrs::vec_ptype_full
vec_ptype_full.unsplash_photo <- function(x, ...) {
  "unsplash_photo"
}

# Two photographs are the same when they have the same id, whatever the
# rest of their metadata: unique() and matching work on ids.
#' @exportS3Method vctrs::vec_proxy_equal
vec_proxy_equal.unsplash_photo <- function(x, ...) {
  vctrs::field(x, "id")
}

#' @export
as.character.unsplash_photo <- function(x, ...) {
  vctrs::field(x, "id")
}

#' Test if an object is a vector of Unsplash photographs
#'
#' @param x An object.
#' @returns `TRUE` if `x` is a vector of photographs, as in the `photo`
#'   column of [unsplash_search()].
#' @export
#' @examples
#' is_unsplash_photo("6zR3rFwom1s")
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_search("conflict bird")
#' is_unsplash_photo(photos$photo)
is_unsplash_photo <- function(x) {
  inherits(x, "unsplash_photo")
}

coalesce_chr <- function(x, y) {
  missing <- is.na(x)
  x[missing] <- y[missing]
  x
}

# Alternative text: the one from Unsplash, or the photographer's description.
default_alt <- function(photo) {
  alt <- coalesce_chr(
    vctrs::field(photo, "alt_description"),
    vctrs::field(photo, "description")
  )
  alt[is.na(alt)] <- ""
  alt
}
