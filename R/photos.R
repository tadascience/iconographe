# The tibble of search results: one row per photograph, the photographs
# themselves in `photo`, and plain columns to explore them. Its class only
# changes how it prints: the columns that matter to choose a photograph
# first, the others named in the footer.
photos_tibble <- function(photo) {
  width <- vctrs::field(photo, "width")
  height <- vctrs::field(photo, "height")
  description <- vctrs::field(photo, "description")
  alt <- vctrs::field(photo, "alt_description")

  new_photos(tibble::tibble(
    photo = photo,
    photographer = vctrs::field(photo, "photographer"),
    aspect_ratio = width / height,
    description = coalesce_chr(description, alt),
    created_at = vctrs::field(photo, "created_at"),
    width = width,
    height = height,
    color = vctrs::field(photo, "color"),
    sponsor = vctrs::field(photo, "sponsor")
  ))
}

new_photos <- function(x) {
  tibble::new_tibble(x, class = "iconographe_photos")
}

# Columns left out of the printout, unless they say something: sponsor shows
# when a photograph is sponsored. Columns the user adds always show, and once
# they select columns, all of those they kept show.
quiet_columns <- function(x) {
  main <- c(
    "photo",
    "photographer",
    "aspect_ratio",
    "description",
    "created_at"
  )
  if (!all(main %in% names(x))) {
    return(character())
  }
  quiet <- c("width", "height", "color", "sponsor")
  if ("sponsor" %in% names(x) && any(!is.na(x$sponsor))) {
    quiet <- setdiff(quiet, "sponsor")
  }
  intersect(quiet, names(x))
}

#' @export
format.iconographe_photos <- function(x, ...) {
  quiet <- quiet_columns(x)
  view <- tibble::as_tibble(x)
  view <- view[setdiff(names(view), quiet)]
  view <- tibble::new_tibble(view, class = "iconographe_photos_view")
  attr(view, "quiet") <- quiet
  attr(view, "full_dim") <- dim(x)
  format(view, ...)
}

#' @export
print.iconographe_photos <- function(x, ...) {
  writeLines(format(x, ...))
  invisible(x)
}

#' @exportS3Method pillar::tbl_sum
tbl_sum.iconographe_photos_view <- function(x, ...) {
  dims <- attr(x, "full_dim")
  c("A tibble" = paste(format(dims, big.mark = ","), collapse = " \u00d7 "))
}

#' @exportS3Method pillar::tbl_format_footer
tbl_format_footer.iconographe_photos_view <- function(x, setup, ...) {
  footer <- NextMethod()
  quiet <- attr(x, "quiet")
  if (length(quiet) == 0) {
    return(footer)
  }
  c(
    footer,
    pillar::style_subtle(paste0(
      "# Also: ",
      paste(quiet, collapse = ", ")
    ))
  )
}

# Combining and casting keep the class, as other tibbles do.

#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.iconographe_photos.iconographe_photos <- function(x, y, ...) {
  new_photos(vctrs::tib_ptype2(x, y, ...))
}

#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.iconographe_photos.tbl_df <- function(x, y, ...) {
  vctrs::tib_ptype2(x, y, ...)
}

#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.tbl_df.iconographe_photos <- function(x, y, ...) {
  vctrs::tib_ptype2(x, y, ...)
}

#' @exportS3Method vctrs::vec_cast
vec_cast.iconographe_photos.iconographe_photos <- function(x, to, ...) {
  new_photos(vctrs::tib_cast(x, to, ...))
}

#' @exportS3Method vctrs::vec_cast
vec_cast.tbl_df.iconographe_photos <- function(x, to, ...) {
  vctrs::tib_cast(x, to, ...)
}
