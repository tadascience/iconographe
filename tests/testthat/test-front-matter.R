test_that("front matter records the photograph, its author and its image", {
  withr::local_options(iconographe.app_name = "my_blog")
  local_used()
  photo <- photos_from_json(list(fake_photo("a")))

  expect_snapshot({
    unsplash_front_matter(photo, track = FALSE)
    unsplash_front_matter(photo, "quarto", track = FALSE)
    unsplash_front_matter(
      photo,
      "quarto",
      width = 1200,
      alt = "Mine",
      track = FALSE
    )
  })
  expect_equal(the$used, character())
})

test_that("front matter registers the use of the photograph, by default", {
  withr::local_options(iconographe.app_name = "my_blog")
  local_key()
  local_used()
  api <- local_api(fake_response(list(url = "x")))
  unsplash_front_matter(photos_from_json(list(fake_photo("a"))))

  expect_length(api$list, 1)
  expect_equal(the$used, "a")
})

test_that("values cannot break out of the YAML", {
  expect_equal(
    yaml_field("author", "A \"b\" \\ c: d #e\nevil: true"),
    "author: \"A \\\"b\\\" \\\\ c: d #e evil: true\""
  )
})

test_that("front matter is copied only when asked, and after its use", {
  withr::local_options(iconographe.app_name = "my_blog")
  copied <- character()
  local_mocked_bindings(copy_text = function(x) copied <<- c(copied, x))
  photo <- photos_from_json(list(fake_photo("a")))

  unsplash_front_matter(photo, track = FALSE, copy = FALSE)
  expect_length(copied, 0)
  out <- unsplash_front_matter(photo, track = FALSE, copy = TRUE)
  expect_equal(copied, format(out))

  # Without a registered use, nothing is copied.
  local_used()
  local_key("")
  expect_error(
    unsplash_front_matter(photo, copy = TRUE),
    class = "iconographe_error_auth"
  )
  expect_length(copied, 1)
})

test_that("front matter takes one photograph and valid arguments", {
  photo <- photos_from_json(lapply(c("a", "b"), fake_photo))
  expect_snapshot(error = TRUE, {
    unsplash_front_matter(1)
    unsplash_front_matter(c("a", "b"))
    unsplash_front_matter(photo)
    unsplash_front_matter(photo[1], "jekyll")
    unsplash_front_matter(photo[1], alt = 1)
    unsplash_front_matter(photo[1], track = NA)
  })
})
