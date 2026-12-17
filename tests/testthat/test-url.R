test_that("URLs start from the raw image and keep ixid", {
  photo <- photos_from_json(list(fake_photo("a"), fake_photo("b")))

  expect_equal(
    unsplash_url(photo),
    c(
      "https://images.unsplash.com/photo-a?ixid=fakea",
      "https://images.unsplash.com/photo-b?ixid=fakeb"
    )
  )
  expect_equal(
    unsplash_url(photo[1], width = 800),
    "https://images.unsplash.com/photo-a?ixid=fakea&w=800"
  )
  expect_equal(
    unsplash_url(
      photo[1],
      width = 400,
      height = 300,
      fit = "crop",
      crop = c("faces", "top")
    ),
    "https://images.unsplash.com/photo-a?ixid=fakea&w=400&h=300&fit=crop&crop=faces%2Ctop"
  )
  expect_equal(
    unsplash_url(photo[1], format = "auto", quality = 80, dpr = 2),
    "https://images.unsplash.com/photo-a?ixid=fakea&auto=format&q=80&dpr=2"
  )
  expect_equal(
    unsplash_url(photo[1], format = "webp"),
    "https://images.unsplash.com/photo-a?ixid=fakea&fm=webp"
  )
})

test_that("parameters already in the URL are replaced, not repeated", {
  photo <- fake_photo("a")
  photo$urls$raw <- "https://images.unsplash.com/photo-a?ixid=fakea&ixlib=rb-4.1.0&w=100"
  out <- unsplash_url(photos_from_json(list(photo)), width = 800)
  expect_equal(
    out,
    "https://images.unsplash.com/photo-a?ixid=fakea&ixlib=rb-4.1.0&w=800"
  )
})

test_that("URLs need photographs and valid parameters, and make no request", {
  httr2::local_mocked_responses(function(req) stop("No request expected"))
  photo <- photos_from_json(list(fake_photo("a")))

  expect_snapshot(error = TRUE, {
    unsplash_url("a")
    unsplash_url(photo, width = 0)
    unsplash_url(photo, fit = "cover")
    unsplash_url(photo, format = "gif")
  })
  expect_equal(unsplash_url(photo[0]), character())
})
