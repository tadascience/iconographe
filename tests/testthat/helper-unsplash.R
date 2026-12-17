# Fabricated API objects: the tests never use real photographs' metadata,
# the network or a real key.

fake_photo <- function(id, name = paste("Photographer", id), ...) {
  utils::modifyList(
    list(
      id = id,
      slug = paste0("fake-photo-", id),
      created_at = "2024-05-03T11:00:28-04:00",
      width = 6000L,
      height = 4000L,
      color = "#60544D",
      blur_hash = "LoC%a7IoIVxZ_NM|M{s:%hRjWAo0",
      description = paste("Description of", id),
      alt_description = paste("Alternative text of", id),
      urls = list(
        raw = paste0(
          "https://images.unsplash.com/photo-",
          id,
          "?ixid=fake",
          id
        ),
        full = paste0(
          "https://images.unsplash.com/photo-",
          id,
          "?ixid=fake",
          id,
          "&q=85"
        ),
        regular = paste0(
          "https://images.unsplash.com/photo-",
          id,
          "?ixid=fake",
          id,
          "&w=1080"
        ),
        small = paste0(
          "https://images.unsplash.com/photo-",
          id,
          "?ixid=fake",
          id,
          "&w=400"
        ),
        thumb = paste0(
          "https://images.unsplash.com/photo-",
          id,
          "?ixid=fake",
          id,
          "&w=200"
        )
      ),
      links = list(
        self = paste0("https://api.unsplash.com/photos/", id),
        html = paste0("https://unsplash.com/photos/", id),
        download = paste0("https://unsplash.com/photos/", id, "/download"),
        download_location = paste0(
          "https://api.unsplash.com/photos/",
          id,
          "/download?ixid=fake",
          id
        )
      ),
      user = list(
        id = paste0("user-", id),
        username = paste0("user_", id),
        name = name,
        links = list(html = paste0("https://unsplash.com/@user_", id))
      )
    ),
    list(...)
  )
}

fake_sponsored_photo <- function(id, sponsor = "Fake Brand") {
  fake_photo(
    id,
    sponsorship = list(
      impression_urls = list(),
      tagline = "A fake tagline",
      tagline_url = "https://example.com",
      sponsor = list(id = "sponsor-1", username = "fakebrand", name = sponsor)
    )
  )
}

fake_search_page <- function(ids, total = length(ids), total_pages = 1L) {
  list(
    total = total,
    total_pages = total_pages,
    results = lapply(ids, fake_photo)
  )
}

fake_response <- function(
  body = list(),
  status = 200L,
  remaining = 49L,
  headers = list()
) {
  httr2::response_json(
    status_code = status,
    headers = c(
      list(
        `X-Ratelimit-Limit` = "50",
        `X-Ratelimit-Remaining` = as.character(remaining)
      ),
      headers
    ),
    body = body
  )
}

local_key <- function(key = "fake-access-key", env = parent.frame()) {
  withr::local_envvar(UNSPLASH_ACCESS_KEY = key, .local_envir = env)
}

# Mocks the API with responses served in order, and records the requests.
local_api <- function(..., env = parent.frame()) {
  responses <- list(...)
  requests <- new.env()
  requests$list <- list()
  httr2::local_mocked_responses(
    function(req) {
      requests$list <- c(requests$list, list(req))
      i <- length(requests$list)
      if (i > length(responses)) {
        stop("Unexpected request to ", req$url)
      }
      responses[[i]]
    },
    env = env
  )
  requests
}

# Forgets the photographs registered in this session, for one test.
local_used <- function(env = parent.frame()) {
  state <- utils::getFromNamespace("the", "iconographe")
  old <- state$used
  state$used <- character()
  withr::defer(state$used <- old, envir = env)
}

# Forgets the photographs seen in this session, for one test.
local_seen <- function(env = parent.frame()) {
  state <- utils::getFromNamespace("the", "iconographe")
  old <- state$seen
  state$seen <- new.env(parent = emptyenv())
  withr::defer(state$seen <- old, envir = env)
}

# A console that shows links, and runs code from them or not.
local_links <- function(run = FALSE, env = parent.frame()) {
  withr::local_options(
    cli.hyperlink = TRUE,
    cli.hyperlink_run = run,
    cli.hyperlink_run_url_format = NULL,
    .local_envir = env
  )
  withr::local_envvar(
    R_CLI_HYPERLINK_MODE = NA,
    RSTUDIO = NA,
    .local_envir = env
  )
}
