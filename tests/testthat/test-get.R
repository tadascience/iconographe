test_that("photographs are fetched by id, in order, once each", {
  local_key()
  local_seen()
  api <- local_api(
    fake_response(fake_photo("b")),
    fake_response(fake_photo("a"))
  )
  photos <- unsplash_photo(c("b", "a", "b"))

  expect_s3_class(photos, "iconographe_photos")
  expect_equal(as.character(photos$photo), c("b", "a", "b"))
  expect_equal(
    vapply(api$list, function(req) req$url, character(1)),
    paste0("https://api.unsplash.com/photos/", c("b", "a"))
  )
  expect_equal(nrow(unsplash_photo(character())), 0)
})

test_that("random photographs take one request, with their criteria", {
  local_key()
  local_seen()
  local_used()
  api <- local_api(
    fake_response(list(fake_photo("a"), fake_photo("b"))),
    fake_response(list(fake_photo("c")))
  )
  photos <- unsplash_random(
    2,
    query = "conflict bird",
    orientation = "landscape",
    username = "ada"
  )
  expect_equal(as.character(photos$photo), c("a", "b"))
  unsplash_random(collections = c(1, 2), topics = c("x", "y"))

  expect_length(api$list, 2)
  first <- httr2::url_parse(api$list[[1]]$url)
  expect_equal(first$path, "/photos/random")
  expect_mapequal(
    first$query,
    list(
      count = "2",
      query = "conflict bird",
      orientation = "landscape",
      content_filter = "low",
      username = "ada"
    )
  )
  second <- httr2::url_parse(api$list[[2]]$url)$query
  expect_equal(second$count, "1")
  expect_equal(second$collections, "1,2")
  expect_equal(second$topics, "x,y")

  # Seen photographs need no request, and none is registered as used.
  unsplash_photo("a")
  expect_length(api$list, 2)
  expect_equal(the$used, character())
})

test_that("a missing photograph is named", {
  local_key()
  local_seen()
  missing <- fake_response(
    list(errors = list("Couldn't find Photo")),
    status = 404L
  )
  local_api(fake_response(fake_photo("a")), missing, missing)
  expect_error(
    unsplash_photo(c("a", "nope")),
    class = "iconographe_error_not_found"
  )
  expect_snapshot(unsplash_photo(c("a", "nope")), error = TRUE)
})

test_that("invalid arguments are refused before any request", {
  api <- local_api()
  expect_snapshot(error = TRUE, {
    unsplash_photo(1)
    unsplash_photo("random?count=30")
    unsplash_random(31)
    unsplash_random(query = "bird", topics = "nature")
    unsplash_random(orientation = "square")
    unsplash_random(1, "bird")
  })
  expect_length(api$list, 0)
})

test_that("the photograph Unsplash answers with is the one returned", {
  local_key()
  local_seen()
  local_api(fake_response(fake_photo("a")))
  photos <- unsplash_photo("fake-photo-a")
  expect_equal(as.character(photos$photo), "a")
})

test_that("photographs can be given by id wherever they are used", {
  withr::local_options(iconographe.app_name = "my_blog")
  local_key()
  local_seen()
  local_used()
  api <- local_api(fake_response(fake_search_page(c("a", "b"))))
  photo <- unsplash_search("conflict bird")$photo
  ids <- c("a", "b")

  expect_identical(unsplash_credit(ids), unsplash_credit(photo))
  expect_identical(unsplash_url(ids, width = 8), unsplash_url(photo, width = 8))
  expect_identical(
    unsplash_markdown(ids, track = FALSE),
    unsplash_markdown(photo, track = FALSE)
  )
  expect_identical(
    unsplash_front_matter("a", "quarto", track = FALSE),
    unsplash_front_matter(photo[1], "quarto", track = FALSE)
  )
  # Seen in the search: no other request.
  expect_length(api$list, 1)
})

test_that("an id not seen in this session is requested, then used", {
  withr::local_options(iconographe.app_name = "my_blog")
  local_key()
  local_seen()
  local_used()
  api <- local_api(
    fake_response(fake_photo("a")),
    fake_response(list(url = "x"))
  )
  out <- unsplash_front_matter("a")

  expect_match(out, "author: \"Photographer a\"", fixed = TRUE)
  paths <- vapply(
    api$list,
    function(req) httr2::url_parse(req$url)$path,
    character(1)
  )
  expect_equal(paths, c("/photos/a", "/photos/a/download"))
})

test_that("invalid ids and arguments are refused before any request", {
  local_key()
  local_seen()
  api <- local_api()
  expect_snapshot(error = TRUE, {
    unsplash_markdown("../me")
    unsplash_credit(NA_character_)
    unsplash_use("a b")
    unsplash_url("a", width = 0)
    unsplash_markdown("a", alt = 1)
    unsplash_front_matter("a", track = NA)
  })
  expect_length(api$list, 0)
})
