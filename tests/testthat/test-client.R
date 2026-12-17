test_that("a missing key is an authentication error that says how to set it", {
  withr::local_envvar(UNSPLASH_ACCESS_KEY = "")
  expect_error(unsplash_search("cats"), class = "iconographe_error_auth")
  expect_snapshot(unsplash_search("cats"), error = TRUE)
})

test_that("the key goes in a redacted header, never in the URL", {
  local_key("secret-key-123")
  req <- unsplash_request("search/photos", query = "cats")

  expect_false(grepl("secret-key-123", req$url))
  expect_equal(req$headers$`Accept-Version`, "v1")
  expect_false(grepl(
    "secret-key-123",
    paste(capture.output(print(req)), collapse = "\n")
  ))
  expect_equal(
    httr2::req_get_headers(req, redacted = "reveal")$Authorization,
    "Client-ID secret-key-123"
  )
})

test_that("server errors are retried, rate limits are not", {
  local_key()
  req <- unsplash_request("photos")
  transient <- req$policies$retry_is_transient
  expect_true(transient(httr2::response(503)))
  expect_true(transient(httr2::response(500)))
  expect_false(transient(httr2::response(403)))
  expect_false(transient(httr2::response(429)))
})

test_that("API errors become classed conditions with the API's messages", {
  local_key()

  local_api(fake_response(
    list(errors = list("OAuth error: The access token is invalid")),
    status = 401L
  ))
  expect_error(unsplash_search("cats"), class = "iconographe_error_auth")

  local_api(fake_response(
    list(errors = list("Couldn't find Photo")),
    status = 404L
  ))
  expect_error(unsplash_search("cats"), class = "iconographe_error_not_found")

  local_api(fake_response(
    list(errors = list("Something went wrong")),
    status = 500L
  ))
  expect_error(unsplash_search("cats"), class = "iconographe_error_api")

  local_api(fake_response(
    list(errors = list("Couldn't find {thing}")),
    status = 404L
  ))
  expect_snapshot(unsplash_search("cats"), error = TRUE)
})

test_that("an exceeded rate limit is recognised, in JSON or text", {
  local_key()

  local_api(fake_response(status = 403L, remaining = 0L))
  expect_error(unsplash_search("cats"), class = "iconographe_error_rate_limit")

  local_api(httr2::response(
    status_code = 403L,
    headers = list(`Content-Type` = "text/plain"),
    body = charToRaw("Rate Limit Exceeded")
  ))
  expect_error(unsplash_search("cats"), class = "iconographe_error_rate_limit")

  local_api(fake_response(status = 429L, remaining = 0L))
  expect_snapshot(unsplash_search("cats"), error = TRUE)
})

test_that("a response that is not JSON is an API error", {
  local_key()
  local_api(httr2::response(
    status_code = 200L,
    headers = list(`Content-Type` = "application/json"),
    body = charToRaw("{not json")
  ))
  expect_error(unsplash_search("cats"), class = "iconographe_error_api")
})

test_that("the rate limit of the last response is kept", {
  local_key()
  local_api(fake_response(fake_search_page("a"), remaining = 37L))
  unsplash_search("cats")
  expect_equal(unsplash_rate_limit()$limit, 50L)
  expect_equal(unsplash_rate_limit()$remaining, 37L)
})
