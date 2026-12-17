#' Get Unsplash photographs by id, or at random
#'
#' `unsplash_photo()` gets photographs by id: one chosen earlier and recorded
#' in a script, for example. `unsplash_random()` gets random photographs, all
#' of them or those matching some criteria.
#'
#' Neither registers a download with Unsplash: only choosing a photograph for
#' use does, see [unsplash_use()].
#'
#' # Requests
#'
#' `unsplash_photo()` makes one request per id, except for photographs
#' already seen in this session, which need none. `unsplash_random()` makes a
#' single request, whatever `n`. Demo applications may make 50 requests an
#' hour, see [unsplash_rate_limit()].
#'
#' @param id Ids of photographs, as `as.character()` gives them from the
#'   `photo` column, or as they end the address of their page on Unsplash.
#' @param n Number of photographs, at most 30.
#' @param query Only photographs matching these search terms. Unsplash does
#'   not combine it with `collections` or `topics`.
#' @param collections,topics Only photographs in these collections or topics:
#'   character vectors of ids.
#' @param username Only photographs by this photographer.
#' @inheritParams unsplash_search
#'
#' @returns A tibble with one row per photograph, with the columns of
#'   [unsplash_search()].
#' @export
#' @examplesIf nzchar(Sys.getenv("UNSPLASH_ACCESS_KEY"))
#' photos <- unsplash_random(2, query = "conflict bird")
#' photos
#'
#' # The same photograph, from its id
#' id <- as.character(photos$photo[1])
#' unsplash_photo(id)
unsplash_photo <- function(id) {
  if (!is.character(id)) {
    cli::cli_abort(
      "{.arg id} must be a character vector of ids, not {.obj_type_friendly {id}}."
    )
  }
  photos_tibble(photos_by_id(id))
}

#' @rdname unsplash_photo
#' @export
unsplash_random <- function(
  n = 1,
  ...,
  query = NULL,
  orientation = NULL,
  content_filter = c("low", "high"),
  collections = NULL,
  topics = NULL,
  username = NULL
) {
  rlang::check_dots_empty()
  check_count(n, max = 30)
  if (!is.null(query)) {
    check_string(query)
    if (!is.null(collections) || !is.null(topics)) {
      cli::cli_abort(
        "{.arg query} can't be combined with {.arg collections} or {.arg topics}."
      )
    }
  }
  if (!is.null(orientation)) {
    orientation <- rlang::arg_match(orientation, orientations)
  }
  content_filter <- rlang::arg_match(content_filter)
  if (!is.null(collections)) {
    collections <- paste(collections, collapse = ",")
  }
  if (!is.null(topics)) {
    topics <- paste(topics, collapse = ",")
  }
  if (!is.null(username)) {
    check_string(username)
  }

  # With `count`, the API sends an array, even for a single photograph.
  req <- unsplash_request(
    "photos/random",
    count = n,
    query = query,
    orientation = orientation,
    content_filter = content_filter,
    collections = collections,
    topics = topics,
    username = username
  )
  body <- unsplash_perform(req)$body
  photos_tibble(remember_photos(photos_from_json(body)))
}
