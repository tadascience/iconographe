test_that("search sends the query and its options", {
  local_key()
  api <- local_api(fake_response(fake_search_page(c("a", "b"))))

  photos <- unsplash_search(
    "conflict bird",
    orientation = "landscape",
    color = "blue",
    collections = c("1", "2"),
    per_page = 20
  )

  url <- httr2::url_parse(api$list[[1]]$url)
  expect_equal(url$path, "/search/photos")
  expect_equal(url$query$query, "conflict bird")
  expect_equal(url$query$orientation, "landscape")
  expect_equal(url$query$color, "blue")
  expect_equal(url$query$collections, "1,2")
  expect_equal(url$query$per_page, "20")
  expect_equal(url$query$order_by, "relevant")
  expect_null(url$query$client_id)

  expect_equal(as.character(photos$photo), c("a", "b"))
  expect_equal(attr(photos, "total"), 2L)
})

test_that("search fetches one page by default", {
  local_key()
  api <- local_api(fake_response(fake_search_page(
    c("a", "b"),
    total = 40L,
    total_pages = 20L
  )))

  photos <- unsplash_search("cats", per_page = 2)
  expect_length(api$list, 1)
  expect_equal(nrow(photos), 2)
  expect_equal(attr(photos, "total"), 40L)
})

test_that("search fetches several pages, and stops at the last", {
  local_key()
  api <- local_api(
    fake_response(fake_search_page(c("a", "b"), total = 3L, total_pages = 2L)),
    fake_response(fake_search_page("c", total = 3L, total_pages = 2L))
  )

  photos <- unsplash_search("cats", per_page = 2, pages = 5)
  expect_length(api$list, 2)
  expect_equal(as.character(photos$photo), c("a", "b", "c"))
  expect_equal(httr2::url_parse(api$list[[2]]$url)$query$page, "2")
})

test_that("an empty search returns an empty tibble of the same type", {
  local_key()
  local_api(fake_response(fake_search_page(
    character(),
    total = 0L,
    total_pages = 0L
  )))

  photos <- unsplash_search("nothing matches this")
  expect_equal(nrow(photos), 0)
  expect_s3_class(photos$photo, "unsplash_photo")
  expect_identical(
    lapply(photos, class),
    lapply(photos_tibble(photos_from_json(list())), class)
  )
})

test_that("search checks its arguments before any request", {
  local_key()
  httr2::local_mocked_responses(function(req) stop("No request expected"))

  expect_snapshot(error = TRUE, {
    unsplash_search(c("a", "b"))
    unsplash_search("cats", orientation = "wide")
    unsplash_search("cats", color = "pink")
    unsplash_search("cats", per_page = 50)
    unsplash_search("cats", pages = 0)
    unsplash_search("cats", "landscape")
  })
})
