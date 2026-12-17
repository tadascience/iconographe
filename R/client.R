unsplash_base_url <- "https://api.unsplash.com"

# Rate limit reported by the last response: Unsplash sends it with every
# response, and printing it needs no request.
the <- new.env(parent = emptyenv())
the$rate_limit <- NULL

unsplash_key <- function(call = rlang::caller_env()) {
  key <- Sys.getenv("UNSPLASH_ACCESS_KEY")
  if (!nzchar(key)) {
    cli::cli_abort(
      c(
        "No Unsplash access key.",
        i = "Register an application at {.url https://unsplash.com/oauth/applications},
             then set {.envvar UNSPLASH_ACCESS_KEY} to its access key,
             for example in {.file ~/.Renviron}."
      ),
      class = c("iconographe_error_auth", "iconographe_error"),
      call = call
    )
  }
  key
}

# A request to the API. The key only ever goes in the Authorization header,
# which httr2 redacts when printing the request: never in the URL.
unsplash_request <- function(path, ..., call = rlang::caller_env()) {
  httr2::request(unsplash_base_url) |>
    httr2::req_url_path_append(path) |>
    httr2::req_url_query(...) |>
    unsplash_authorise(call = call)
}

# A request to a URL the API returned, such as a photograph's
# download_location. The key goes only to the API itself: any other URL is
# refused before the request is made.
unsplash_request_url <- function(url, call = rlang::caller_env()) {
  parsed <- tryCatch(httr2::url_parse(url), error = function(e) NULL)
  ok <- !is.null(parsed) &&
    identical(parsed$scheme, "https") &&
    identical(parsed$hostname, "api.unsplash.com") &&
    is.null(parsed$username) &&
    is.null(parsed$port)
  if (!ok) {
    cli::cli_abort(
      "Not an Unsplash API URL: {.url {url}}.",
      class = c("iconographe_error_url", "iconographe_error"),
      call = call
    )
  }
  httr2::request(url) |>
    unsplash_authorise(call = call)
}

unsplash_authorise <- function(req, call = rlang::caller_env()) {
  key <- unsplash_key(call = call)
  req |>
    httr2::req_headers(`Accept-Version` = "v1") |>
    httr2::req_headers_redacted(Authorization = paste("Client-ID", key)) |>
    httr2::req_user_agent(
      "iconographe (https://github.com/tadascience/iconographe)"
    ) |>
    httr2::req_retry(
      max_tries = 3,
      is_transient = function(resp) httr2::resp_status(resp) %in% c(500, 503)
    ) |>
    httr2::req_error(is_error = function(resp) FALSE)
}

# Performs a request and returns its parsed JSON body, or signals a classed
# error.
unsplash_perform <- function(req, call = rlang::caller_env()) {
  resp <- httr2::req_perform(req, error_call = call)
  record_rate_limit(resp)

  status <- httr2::resp_status(resp)
  if (status >= 400) {
    abort_api(resp, call = call)
  }

  body <- tryCatch(
    httr2::resp_body_json(resp, simplifyVector = FALSE),
    error = function(e) {
      cli::cli_abort(
        "Unsplash sent a response that is not valid JSON.",
        class = c("iconographe_error_api", "iconographe_error"),
        status = status,
        call = call,
        parent = e
      )
    }
  )
  list(body = body, resp = resp)
}

record_rate_limit <- function(resp) {
  limit <- httr2::resp_header(resp, "X-Ratelimit-Limit")
  remaining <- httr2::resp_header(resp, "X-Ratelimit-Remaining")
  if (!is.null(limit) && !is.null(remaining)) {
    the$rate_limit <- list(
      limit = as.integer(limit),
      remaining = as.integer(remaining),
      time = Sys.time()
    )
  }
}

# The API's own messages: {"errors": [...]} in JSON, or plain text such as
# "Rate Limit Exceeded".
api_messages <- function(resp) {
  if (!httr2::resp_has_body(resp)) {
    return(character())
  }
  body <- tryCatch(
    httr2::resp_body_json(resp, simplifyVector = FALSE),
    error = function(e) NULL
  )
  if (!is.list(body)) {
    body <- NULL
  }
  if (!is.null(body)) {
    return(as.character(unlist(body$errors)))
  }
  text <- tryCatch(httr2::resp_body_string(resp), error = function(e) "")
  text <- trimws(text)
  if (nzchar(text) && nchar(text) < 200) text else character()
}

abort_api <- function(resp, call) {
  status <- httr2::resp_status(resp)
  messages <- api_messages(resp)
  remaining <- httr2::resp_header(resp, "X-Ratelimit-Remaining")
  rate_limited <- status == 429 ||
    (status == 403 &&
      (identical(remaining, "0") ||
        any(grepl("rate limit", messages, ignore.case = TRUE))))

  # cli interpolates {}, which the API's messages must not trigger.
  messages <- gsub("\\}", "}}", gsub("\\{", "{{", messages))

  kind <- if (rate_limited) {
    "rate_limit"
  } else if (status == 401) {
    "auth"
  } else if (status == 404) {
    "not_found"
  } else {
    "api"
  }

  header <- switch(
    kind,
    rate_limit = "Unsplash's rate limit is exceeded.",
    auth = "Unsplash refused the access key (HTTP 401).",
    not_found = "Not found on Unsplash (HTTP 404).",
    api = "Unsplash returned an error (HTTP {status})."
  )
  hint <- switch(
    kind,
    rate_limit = c(
      i = "Demo applications may make 50 requests an hour. Try again later."
    ),
    auth = c(
      i = "Check {.envvar UNSPLASH_ACCESS_KEY}: it must be the access key
           of an Unsplash application, not its secret key."
    ),
    character()
  )

  cli::cli_abort(
    c(header, rlang::set_names(messages, rep("x", length(messages))), hint),
    class = c(
      paste0("iconographe_error_", kind),
      if (kind != "api") "iconographe_error_api",
      "iconographe_error"
    ),
    status = status,
    call = call
  )
}

#' Unsplash rate limit
#'
#' Unsplash limits the number of requests an application makes each hour:
#' 50 for a demo application, 1000 in production. Each response reports
#' the limit and how many requests remain. `unsplash_rate_limit()` returns
#' what the last response said, without making a request.
#'
#' @returns A list with `limit`, `remaining` and `time` (when the last
#'   response arrived), or `NULL` before the first request of the session.
#' @export
#' @examples
#' unsplash_rate_limit()
unsplash_rate_limit <- function() {
  the$rate_limit
}
