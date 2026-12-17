test_that("using a photograph requests its download location, with the key", {
  local_key("secret-key-123")
  local_used()
  api <- local_api(fake_response(list(
    url = "https://images.unsplash.com/photo-a"
  )))

  photo <- photos_from_json(list(fake_photo("a")))
  expect_identical(unsplash_use(photo), photo)

  expect_length(api$list, 1)
  req <- api$list[[1]]
  expect_equal(req$url, "https://api.unsplash.com/photos/a/download?ixid=fakea")
  expect_equal(
    httr2::req_get_headers(req, redacted = "reveal")$Authorization,
    "Client-ID secret-key-123"
  )
})

test_that("a photograph is registered once per session, unless again", {
  local_key()
  local_used()
  api <- local_api(
    fake_response(list(url = "x")),
    fake_response(list(url = "x")),
    fake_response(list(url = "x"))
  )
  photo <- photos_from_json(list(
    fake_photo("a"),
    fake_photo("b"),
    fake_photo("a")
  ))

  unsplash_use(photo)
  expect_length(api$list, 2)

  unsplash_use(photo[1])
  expect_length(api$list, 2)

  unsplash_use(photo[1], again = TRUE)
  expect_length(api$list, 3)
})

test_that("the key is never sent anywhere but the API", {
  local_key()
  local_used()
  httr2::local_mocked_responses(function(req) stop("No request expected"))

  for (location in c(
    "https://example.com/photos/a/download",
    "http://api.unsplash.com/photos/a/download",
    "https://api.unsplash.com.example.com/photos/a/download",
    "https://user@api.unsplash.com/photos/a/download",
    "https://api.unsplash.com:8443/photos/a/download"
  )) {
    photo <- fake_photo("a")
    photo$links$download_location <- location
    expect_error(
      unsplash_use(photos_from_json(list(photo))),
      class = "iconographe_error_url"
    )
  }
})

test_that("a failed registration is not remembered", {
  local_key()
  local_used()
  api <- local_api(
    fake_response(status = 403L, remaining = 0L),
    fake_response(list(url = "x"))
  )
  photo <- photos_from_json(list(fake_photo("a")))

  expect_error(unsplash_use(photo), class = "iconographe_error_rate_limit")
  unsplash_use(photo)
  expect_length(api$list, 2)
})

test_that("search, printing and URLs register nothing", {
  local_key()
  local_used()
  api <- local_api(fake_response(fake_search_page(c("a", "b"))))

  photos <- unsplash_search("conflict bird")
  capture.output(print(photos), print(photos$photo))
  unsplash_url(photos$photo, width = 800)
  unsplash_credit(photos$photo)

  expect_length(api$list, 1)
  expect_equal(httr2::url_parse(api$list[[1]]$url)$path, "/search/photos")
})
