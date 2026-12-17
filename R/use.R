#' Register the use of Unsplash photographs
#'
#' Tells Unsplash that photographs are used: chosen for a blog post, a
#' document or slides. The API guidelines require it whenever an application
#' does "something similar to a download", and Unsplash counts it as a
#' download on the photographer's statistics.
#'
#' [unsplash_markdown()] and the other functions that produce a photograph
#' for a document call it for you. Searching, printing and previewing never
#' do: they are not uses.
#'
#' A photograph is registered once per R session, however many times it is
#' used, unless `again = TRUE`.
#'
#' @param photo Photographs, as in the `photo` column of [unsplash_search()].
#' @param again Register photographs already registered in this session.
#'
#' @returns `photo`, invisibly.
#' @seealso
#'   <https://help.unsplash.com/en/articles/2511258-guideline-triggering-a-download>
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_search("conflict bird")
#' unsplash_use(photos$photo[1])
unsplash_use <- function(photo, again = FALSE) {
  check_photo(photo)
  ids <- vctrs::field(photo, "id")
  locations <- vctrs::field(photo, "download_location")

  for (i in which(!duplicated(ids))) {
    if (!again && ids[[i]] %in% the$used) {
      next
    }
    if (is.na(locations[[i]])) {
      cli::cli_abort(
        "Photograph {.val {ids[[i]]}} has no download location to register its use.",
        class = c("iconographe_error_api", "iconographe_error")
      )
    }
    req <- unsplash_request_url(locations[[i]])
    unsplash_perform(req)
    the$used <- union(the$used, ids[[i]])
  }

  invisible(photo)
}

the$used <- character()
